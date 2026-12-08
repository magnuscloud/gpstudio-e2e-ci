# Migration to Jenkins

Written by `gpstudio migrate`. GP Studio generated the golden path on Jenkins from the settings it read in the old pipeline (GitHub Actions): not a line-by-line copy. This file lists what it mapped and what is left to you. Edit it freely; the next `migrate` run rewrites it.

Assess score: 41 before, 100 with the new pipeline (level 3). Assess could read 96% of the old pipeline.

## Checklist

1. Do the work under *Manual work* below, and recreate the variables marked *recreate* that you still need.
2. Follow `.gpstudio/NEXT_STEPS.md`: the OIDC roles in `.gpstudio/aws-permissions.md` (your IaC creates them), the CI variables marked *new*, and protected environments or approvals.
3. Run the new pipeline on a branch, then on the default branch.
4. Once it runs green, remove the old pipeline files in your own change: `.github/workflows/build.yml`.

## Jobs

| Old job | File | Does | Becomes | Status |
|---|---|---|---|---|
| build | .github/workflows/build.yml:9 | build, sast, sca, image-build, image-scan, push | Build and scan image, Build and test, Code security scans, Promote, sign and release, Push candidate | mapped |
| deploy | .github/workflows/build.yml:38 | deploy | Deploy to DEV, Deploy to INT, Deploy to PROD | mapped |

## Manual work

- **your Dockerfile** (Dockerfile:1): kept as it is, it fails the new pipeline: its image runs as root, which the new pipeline's code scans fail. The new pipeline comes with a hardened Dockerfile (multi-stage, non-root, pinned base images) in its place: overwrite yours with it (--overwrite-edited, or "Also overwrite" in the review), then carry over anything your image still needs

## Variables and secrets

| Name | Status | Where | Why |
|---|---|---|---|
| `AWS_ACCESS_KEY_ID` | replaced | .github/workflows/build.yml:30 | a long-lived cloud key: the new pipeline logs in with OIDC (see .gpstudio/aws-permissions.md); delete the key once the old pipeline is gone |
| `AWS_SECRET_ACCESS_KEY` | replaced | .github/workflows/build.yml:30 | a long-lived cloud key: the new pipeline logs in with OIDC (see .gpstudio/aws-permissions.md); delete the key once the old pipeline is gone |
| `SNYK_TOKEN` | recreate | .github/workflows/build.yml:21 | used by the old pipeline: recreate it in Jenkins only if a step you carry over still needs it |
| `GPSTUDIO_AWS_CI_ROLE_ARN` | new |  | ARN of the CI role (see .gpstudio/aws-permissions.md). Not a secret; kept out of the repo so no account ID is committed. |

## What the new pipeline adds

- GP-PI-08 Pull requests build and scan but never publish or deploy (was fail)
- GP-CR-01 Cloud access by OIDC, no long-lived cloud keys (was fail)
- GP-CR-02 Cloud identity only on the default branch or a deploy environment (was fail)
- GP-CS-01 Secret scanning on full history (was fail)
- GP-CS-04 IaC, manifest and Dockerfile scanning (was fail)
- GP-QG-01 Scanners fail the build (was partial)
- GP-QG-03 Accepted findings recorded in an exceptions file (was fail)
- GP-CT-02 Dockerfile base images pinned by digest (was fail)
- GP-CT-03 Container runs as a non-root user (was fail)
- GP-SC-01 SBOM generated for the release (was fail)
- GP-SC-02 SBOM attached to the image as a signed attestation (was fail)
- GP-SC-03 Release artifact signed (was fail)
- GP-SC-06 Deploys reference the image by digest (was unknown)
- GP-DP-02 Later environments need approval (was fail)
- GP-DP-03 Smoke test after each deploy (was fail)
- GP-MT-01 Dependabot or Renovate keeps pins up to date (was fail)

## Notes

- Assess could read 96% of the old pipeline; the rest is listed under manual work.
