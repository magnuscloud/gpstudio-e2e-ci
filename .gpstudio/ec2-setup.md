
# EC2 setup for gpstudio-e2e-ci

Each deploy sends `.gpstudio/deploy/ec2-install.sh` through SSM Run Command to
the running instances that carry the environment's tag
(`GPSTUDIO_EC2_TARGET_TAG`, `key=value`), one instance at a time. On each
instance it downloads the package from S3 with the instance's own role,
checks its SHA-256, unpacks it to `/opt/gpstudio-e2e-ci/releases/<sha256>`, points
`/opt/gpstudio-e2e-ci/current` at it and restarts the systemd unit `gpstudio-e2e-ci`. If the
service does not stay up, that instance goes back to its previous release
and the rollout stops. The last three releases stay on disk.

GP Studio creates no instances, roles or units: your infrastructure code
does, as follows.

## 1. Instances

| Environment | Tag (`GPSTUDIO_EC2_TARGET_TAG`) | Reads packages from |
|---|---|---|
| DEV | e.g. `app=gpstudio-e2e-ci-dev` | the bucket in GPSTUDIO_CANDIDATE_BUCKET (candidate) |
| INT | e.g. `app=gpstudio-e2e-ci-int` | the bucket in GPSTUDIO_RELEASE_BUCKET (release) |
| PROD | e.g. `app=gpstudio-e2e-ci-prod` | the bucket in GPSTUDIO_RELEASE_BUCKET (release) |

Every instance needs:

- the **SSM agent**, running and registered (Amazon Linux and the Ubuntu AMIs
  ship it), and the `AmazonSSMManagedInstanceCore` policy on its instance
  profile;
- in its instance profile, `s3:GetObject` on
  `arn:aws:s3:::<bucket>/gpstudio-e2e-ci/*` for the bucket in the table (see
  `.gpstudio/aws-permissions.md`); nothing else from this pipeline;
- the **AWS CLI**, `python3` and systemd (Amazon Linux 2023 has all three);
- Node.js 22.

Tag only the instances of one environment with its value: every running
instance with the tag gets the release.

## 2. The service

A user without a login shell runs the service; the release files stay owned by
root, so the service cannot change its own code. An example unit, to install
as `/etc/systemd/system/gpstudio-e2e-ci.service` (adjust the command and the
environment to your app):

```ini
[Unit]
Description=gpstudio-e2e-ci
After=network-online.target
Wants=network-online.target

[Service]
User=gpstudio-e2e-ci
Group=gpstudio-e2e-ci
WorkingDirectory=/opt/gpstudio-e2e-ci/current
Environment=NODE_ENV=production
ExecStart=/usr/bin/node /opt/gpstudio-e2e-ci/current/server.js
Restart=on-failure
RestartSec=5
NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
ReadOnlyPaths=/opt/gpstudio-e2e-ci
StateDirectory=gpstudio-e2e-ci

[Install]
WantedBy=multi-user.target
```

Create the user (`useradd --system --no-create-home --shell /usr/sbin/nologin gpstudio-e2e-ci`),
then `systemctl daemon-reload` and `systemctl enable gpstudio-e2e-ci`. The first deploy
creates `/opt/gpstudio-e2e-ci` and starts the service.

## 3. Rollback

Run CD by hand with an earlier release package (see `.gpstudio/NEXT_STEPS.md`).
If it is one of the last three, the instances switch back without a download.
