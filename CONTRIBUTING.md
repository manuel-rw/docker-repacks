# Contributing

Thanks for helping keep the repacked images up to date. This repository repacks open-source software that is not distributed as a public Docker image; images are rebuilt automatically when upstream changes and pushed to GHCR.

> **No warranty.** Updates from upstream may break the images at any time. Pin consumers to a specific commit SHA tag when stability matters.

## Adding a new image

1. Create `images/<name>/Dockerfile`. It must accept the build args `UPSTREAM_REPO` (upstream `owner/name`) and `UPSTREAM_REF` (commit SHA, tag or branch) and build from that pinned ref. Mirror the upstream build recipe; do not rely on cloning at run time.
2. For one-time run tools, add `images/<name>/entrypoint.sh` that exposes every CLI argument of the tool as an environment variable (see `images/essentia-to-metadata/entrypoint.sh` for the pattern) and passes through any extra `docker run` arguments. Document the ENV mapping in `images/<name>/README.md`.
3. Add `.github/workflows/<name>.yml` with a daily `schedule` trigger and `workflow_dispatch`, calling `.github/workflows/_reusable-build.yml` with the image name, directory, upstream repo and ref.
4. Add a row for the image to the table in the root `README.md`, and link to `SCHEDULING.md` from the tool README if the image is a single-run tool.

## Workflow

- Open a pull request against `main` from a feature branch. Commit messages must follow [Conventional Commits](https://www.conventionalcommits.org/) (e.g. `feat:`, `fix:`, `docs:`, `ci:`), one logical change per commit.
- Do not push directly to `main` except for maintainer housekeeping.
- Every pull request gets a description with a Summary and Verification section.
- The scheduled workflows need `packages: write` permission for `GITHUB_TOKEN` to push to GHCR; this is configured in the reusable workflow already.

## Reporting problems

See [SECURITY.md](SECURITY.md) for how to report vulnerabilities.
