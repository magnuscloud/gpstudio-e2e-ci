# Migration to GitHub Actions

Written by `gpstudio migrate`. GP Studio generated the golden path on GitHub Actions from the settings it read in the old pipeline (Jenkins): not a line-by-line copy. This file lists what it mapped and what is left to you. Edit it freely; the next `migrate` run rewrites it.

Assess score: 27 before, 100 with the new pipeline (level 3). Assess could read 70% of the old pipeline.

## Checklist

1. Do the work under *Manual work* below, and recreate the variables marked *recreate* that you still need.
2. Follow `.gpstudio/NEXT_STEPS.md`: the OIDC roles in `.gpstudio/aws-permissions.md` (your IaC creates them), the CI variables marked *new*, and protected environments or approvals.
3. Run the new pipeline on a branch, then on the default branch.
4. Once it runs green, remove the old pipeline files in your own change: `Jenkinsfile`.

## Jobs

| Old job | File | Does | Becomes | Status |
|---|---|---|---|---|
| Build | Jenkinsfile:11 | build, sca | build, code-scan | mapped |
| Image | Jenkinsfile:17 | image-build, push | image, promote, push-candidate | mapped |
| Deploy to staging | Jenkinsfile:23 | deploy:staging | deploy-staging | mapped |
| Deploy to production | Jenkinsfile:30 | deploy:production | deploy-production | partial: 1 step(s) to carry over by hand |

## Manual work

- **custom step in job Deploy to production: jenkins:notifyTeam** (Jenkinsfile:34): not something GP Studio models: add it to the new pipeline by hand if it is still needed
- **shared-pipeline@v3** (Jenkinsfile:2): outside what GP Studio can read (shared library: its steps are not visible): check what it does and whether the new pipeline needs it
- **your Dockerfile** (Dockerfile:1): kept as it is, it fails the new pipeline: it copies target/app.jar, which only a build outside the image makes, and the new pipeline builds the image from a fresh checkout. The new pipeline comes with a hardened Dockerfile (multi-stage, non-root, pinned base images) in its place: overwrite yours with it (--overwrite-edited, or "Also overwrite" in the review), then carry over anything your image still needs

## Variables and secrets

| Name | Status | Where | Why |
|---|---|---|---|
| `staging-kubeconfig` | replaced | Jenkinsfile:25 | cluster credentials: the new pipeline deploys without them (GitOps or short-lived access) |
| `aws-access-key` | replaced | Jenkinsfile:1 | a long-lived cloud key: the new pipeline logs in with OIDC (see .gpstudio/aws-permissions.md); delete the key once the old pipeline is gone |
| `aws-secret-key` | replaced | Jenkinsfile:1 | a long-lived cloud key: the new pipeline logs in with OIDC (see .gpstudio/aws-permissions.md); delete the key once the old pipeline is gone |
| `GPSTUDIO_AWS_CI_ROLE_ARN` | new |  | ARN of the CI role (see .gpstudio/aws-permissions.md). Not a secret; kept out of the repo so no account ID is committed. |

## What the new pipeline adds

- GP-PI-04 Third-party actions, templates and libraries pinned to a commit SHA (was fail)
- GP-PI-05 Tool and job images pinned by digest (was fail)
- GP-PI-06 No untrusted event data expanded into scripts (was fail)
- GP-PI-08 Pull requests build and scan but never publish or deploy (was fail)
- GP-CR-01 Cloud access by OIDC, no long-lived cloud keys (was fail)
- GP-CS-01 Secret scanning on full history (was unknown)
- GP-CS-02 Static analysis (SAST) (was unknown)
- GP-CS-04 IaC, manifest and Dockerfile scanning (was unknown)
- GP-QG-01 Scanners fail the build (was fail)
- GP-CT-01 Built image is scanned (was unknown)
- GP-CT-02 Dockerfile base images pinned by digest (was fail)
- GP-CT-03 Container runs as a non-root user (was fail)
- GP-SC-01 SBOM generated for the release (was unknown)
- GP-SC-02 SBOM attached to the image as a signed attestation (was unknown)
- GP-SC-03 Release artifact signed (was unknown)
- GP-SC-06 Deploys reference the image by digest (was unknown)
- GP-DP-03 Smoke test after each deploy (was fail)
- GP-DP-04 Deploys serialised per environment (was fail)
- GP-DP-05 Kubernetes deploys hold no long-lived cluster credentials (was fail)
- GP-MT-01 Dependabot or Renovate keeps pins up to date (was fail)

## Notes

- The new pipeline deploys the Kustomize starters in deploy/k8s/; move your own Kubernetes manifests into them (they are created only where missing).
- Assess could read 70% of the old pipeline; the rest is listed under manual work.
