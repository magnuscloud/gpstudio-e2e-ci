# Migration to GitHub Actions

Written by `gpstudio migrate`. GP Studio generated the golden path on GitHub Actions from the settings it read in the old pipeline (GitLab CI): not a line-by-line copy. This file lists what it mapped and what is left to you. Edit it freely; the next `migrate` run rewrites it.

Assess score: 48 before, 100 with the new pipeline (level 3). Assess could read 79% of the old pipeline.

## Checklist

1. Do the work under *Manual work* below, and recreate the variables marked *recreate* that you still need.
2. Follow `.gpstudio/NEXT_STEPS.md`: the OIDC roles in `.gpstudio/aws-permissions.md` (your IaC creates them), the CI variables marked *new*, and protected environments or approvals.
3. Run the new pipeline on a branch, then on the default branch.
4. Once it runs green, remove the old pipeline files in your own change: `.gitlab-ci.yml`, `ci/build.yml`.

## Jobs

| Old job | File | Does | Becomes | Status |
|---|---|---|---|---|
| include Jobs/SAST.gitlab-ci.yml | .gitlab-ci.yml:3 | sast | code-scan | mapped |
| include Jobs/Secret-Detection.gitlab-ci.yml | .gitlab-ci.yml:4 | secrets | code-scan | mapped |
| build | ci/build.yml:1 | build | build | mapped |
| dependency-scan | .gitlab-ci.yml:20 | sca | code-scan | mapped |
| package | .gitlab-ci.yml:27 | image-build, push | image, promote, push-candidate | mapped |
| deploy-staging | .gitlab-ci.yml:34 | deploy:staging | deploy-staging | mapped |
| deploy-production | .gitlab-ci.yml:42 | deploy:production | deploy-production | mapped |

## Manual work

- **platform/ci-templates:/notify.yml@v2.3.0** (.gitlab-ci.yml:5): outside what GP Studio can read (include from another project: its jobs are not visible): check what it does and whether the new pipeline needs it
- **your Dockerfile** (Dockerfile:1): kept as it is, it fails the new pipeline: it copies target/app.jar, which only a build outside the image makes, and the new pipeline builds the image from a fresh checkout. The new pipeline comes with a hardened Dockerfile (multi-stage, non-root, pinned base images) in its place: overwrite yours with it (--overwrite-edited, or "Also overwrite" in the review), then carry over anything your image still needs

## Variables and secrets

| Name | Status | Where | Why |
|---|---|---|---|
| `KUBE_CONFIG` | replaced | .gitlab-ci.yml:39 | cluster credentials: the new pipeline deploys without them (GitOps or short-lived access) |
| `PROD_SECRET_KEY` | replaced | .gitlab-ci.yml:51 | a long-lived cloud key: the new pipeline logs in with OIDC (see .gpstudio/aws-permissions.md); delete the key once the old pipeline is gone |
| `GPSTUDIO_AWS_CI_ROLE_ARN` | new |  | ARN of the CI role (see .gpstudio/aws-permissions.md). Not a secret; kept out of the repo so no account ID is committed. |

## What the new pipeline adds

- GP-PI-01 Token permissions are set and read-only by default (was unknown)
- GP-PI-04 Third-party actions, templates and libraries pinned to a commit SHA (was fail)
- GP-PI-05 Tool and job images pinned by digest (was fail)
- GP-PI-08 Pull requests build and scan but never publish or deploy (was fail)
- GP-CR-01 Cloud access by OIDC, no long-lived cloud keys (was fail)
- GP-CS-01 Secret scanning on full history (was partial)
- GP-CS-04 IaC, manifest and Dockerfile scanning (was unknown)
- GP-QG-01 Scanners fail the build (was partial)
- GP-CT-01 Built image is scanned (was unknown)
- GP-CT-02 Dockerfile base images pinned by digest (was fail)
- GP-CT-03 Container runs as a non-root user (was fail)
- GP-SC-01 SBOM generated for the release (was unknown)
- GP-SC-02 SBOM attached to the image as a signed attestation (was unknown)
- GP-SC-03 Release artifact signed (was unknown)
- GP-SC-06 Deploys reference the image by digest (was unknown)
- GP-DP-01 Environments deployed in order (was fail)
- GP-DP-03 Smoke test after each deploy (was fail)
- GP-DP-04 Deploys serialised per environment (was fail)
- GP-MT-01 Dependabot or Renovate keeps pins up to date (was fail)

## Notes

- Assess could read 79% of the old pipeline; the rest is listed under manual work.
