# Security Policy

## Reporting a vulnerability

**Vulnerabilities in the upstream software** must be reported upstream, to the project this repository repacks. This repository only repackages upstream code and does not accept reports for it. For the images currently published here, see the upstream links in the root [README.md](README.md).

**Image-specific vulnerabilities** — issues in the repackaging itself (the `Dockerfile`, entrypoint scripts, GitHub workflows, or build logic under `images/`) — should be reported privately via GitHub Security Advisories:

[Report a vulnerability](https://github.com/manuel-rw/docker-repacks/security/advisories/new)

Please include the affected image tag, a description of the issue, and reproduction steps if possible. You will receive an acknowledgment within 7 days. There is no bounty program; this is a best-effort personal project.

## Supported versions

Only the `latest` tag and the most recent commit SHA tag of each image are supported. Older tags are unmaintained and may be removed from the registry.
