# Migration to GitHub Actions

Written by `gpstudio migrate`. GP Studio generated the golden path on GitHub Actions from the settings it read in the old pipeline (Azure DevOps): not a line-by-line copy. This file lists what it mapped and what is left to you. Edit it freely; the next `migrate` run rewrites it.

Assess score: 38 before, 100 with the new pipeline (level 3). Assess could read 72% of the old pipeline.

## Checklist

1. Do the work under *Manual work* below, and recreate the variables marked *recreate* that you still need.
2. Follow `.gpstudio/NEXT_STEPS.md`: the OIDC roles in `.gpstudio/aws-permissions.md` (your IaC creates them), the CI variables marked *new*, and protected environments or approvals.
3. Run the new pipeline on a branch, then on the default branch.
4. Once it runs green, remove the old pipeline files in your own change: `azure-pipelines.yml`, `steps/build-image.yml`.

## Jobs

| Old job | File | Does | Becomes | Status |
|---|---|---|---|---|
| Build.build | azure-pipelines.yml:21 | build, sca, image-build, push | build, code-scan, image, publish | mapped |
| DeployDev.dev | azure-pipelines.yml:36 | deploy:dev |  | manual |
| DeployProd.prod | azure-pipelines.yml:51 | deploy:prod |  | manual |

## Manual work

- **deploy:dev in job DeployDev.dev** (azure-pipelines.yml:42): GP Studio does not deploy to this target yet (az webapp deploy --name orders-dev --src-path app.zip): keep this deploy by hand or choose a supported deploy target
- **deploy:prod in job DeployProd.prod** (azure-pipelines.yml:58): GP Studio does not deploy to this target yet (az webapp deploy --name orders --src-path app.zip): keep this deploy by hand or choose a supported deploy target
- **steps/notify.yml@Platform/pipeline-templates@refs/heads/main** (azure-pipelines.yml:57): outside what GP Studio can read (template in another repository: its content is not visible): check what it does and whether the new pipeline needs it
- **your Dockerfile** (Dockerfile:1): kept as it is, it fails the new pipeline: it copies target/app.jar, which only a build outside the image makes, and the new pipeline builds the image from a fresh checkout. The new pipeline comes with a hardened Dockerfile (multi-stage, non-root, pinned base images) in its place: overwrite yours with it (--overwrite-edited, or "Also overwrite" in the review), then carry over anything your image still needs

## Variables and secrets

| Name | Status | Where | Why |
|---|---|---|---|
| `GPSTUDIO_AWS_CI_ROLE_ARN` | new |  | ARN of the CI role (see .gpstudio/aws-permissions.md). Not a secret; kept out of the repo so no account ID is committed. |

## What the new pipeline adds

- GP-PI-01 Token permissions are set and read-only by default (was unknown)
- GP-PI-04 Third-party actions, templates and libraries pinned to a commit SHA (was fail)
- GP-PI-06 No untrusted event data expanded into scripts (was fail)
- GP-PI-07 Checkout does not keep the token on disk (was fail)
- GP-PI-08 Pull requests build and scan but never publish or deploy (was fail)
- GP-CR-01 Cloud access by OIDC, no long-lived cloud keys (was unknown)
- GP-CR-02 Cloud identity only on the default branch or a deploy environment (was fail)
- GP-CS-01 Secret scanning on full history (was unknown)
- GP-CS-02 Static analysis (SAST) (was unknown)
- GP-CS-04 IaC, manifest and Dockerfile scanning (was unknown)
- GP-QG-01 Scanners fail the build (was fail)
- GP-CT-01 Built image is scanned (was unknown)
- GP-SC-01 SBOM generated for the release (was unknown)
- GP-SC-02 SBOM attached to the image as a signed attestation (was unknown)
- GP-SC-03 Release artifact signed (was unknown)
- GP-MT-01 Dependabot or Renovate keeps pins up to date (was fail)

## Notes

- Assess could read 72% of the old pipeline; the rest is listed under manual work.
