# docker-repacks

Repacks of open-source software that is not distributed as a public Docker image (or requires cloning the code instead of pulling from a central registry). Images are rebuilt automatically when upstream changes and pushed to GHCR.

> **No warranty.** Updates from upstream may break the images at any time. Pin to a specific commit SHA tag (e.g. `:a1b2c3d`) if you need stability.

## Images

| Image | Upstream |
| --- | --- |
| `ghcr.io/manuel-rw/docker-repacks/essentia-to-metadata` | [WB2024/Essentia-to-Metadata](https://github.com/WB2024/Essentia-to-Metadata) |

Each image is tagged with the upstream commit SHA it was built from, plus `latest`.

## Usage: essentia-to-metadata

One-time run tool: all CLI arguments of the upstream tagger are exposed as environment variables, so a single `docker run` needs no command-line arguments:

```bash
docker run --rm \
  -v /path/to/music:/music \
  -e MUSIC_PATH=/music \
  -e AUTO=true \
  -e DRY_RUN=true \
  ghcr.io/manuel-rw/docker-repacks/essentia-to-metadata:latest
```

Extra arguments can still be appended after the image name and are passed through to the tagger.

### Environment variables

| ENV | Default | Upstream CLI argument |
| --- | --- | --- |
| `MUSIC_PATH` | `/music` | positional `path` |
| `AUTO` | `true` | `--auto` |
| `SINGLE_FILE` | `false` | `--single-file` |
| `GENRES` | unset (upstream default 3) | `--genres` |
| `GENRE_THRESHOLD` | unset | `--genre-threshold` |
| `GENRE_FORMAT` | unset | `--genre-format` |
| `NO_GENRES` | `false` | `--no-genres` |
| `NO_MOODS` | `false` | `--no-moods` |
| `MOOD_THRESHOLD` | unset | `--mood-threshold` |
| `DRY_RUN` | `false` | `--dry-run` |
| `NO_CONFIDENCE_TAGS` | `false` | `--no-confidence-tags` |
| `OVERWRITE` | `false` | `--overwrite` |
| `QUIET` | `false` | `--quiet` |
| `LOG_DIR` | unset | `--log-dir` |
| `LIBRARY` | unset | `--library` |
| `MODEL_DIR` | `/app/essentia_models` | `--model-dir` |

Boolean ENVs accept `true`/`false` (anything other than `true` is treated as `false`).

## Scheduling interval runs

The image is a single-run tool, so schedule the container itself. Examples for re-tagging a music library every night at 03:00:

**Host cron:**

```cron
0 3 * * * docker run --rm -v /srv/music:/music -e AUTO=true ghcr.io/manuel-rw/docker-repacks/essentia-to-metadata:latest >> /var/log/essentia-tagger.log 2>&1
```

**systemd timer** (`/etc/systemd/system/essentia-tagger.service` + `.timer` with `OnCalendar=*-*-* 03:00:00`).

**Docker-only loop** (run every 24 h inside one long-lived container):

```bash
docker run -d --name essentia-tagger \
  -v /srv/music:/music \
  --entrypoint sh ghcr.io/manuel-rw/docker-repacks/essentia-to-metadata:latest \
  -c 'while true; do /usr/local/bin/entrypoint.sh; sleep 86400; done'
```

**Kubernetes CronJob:**

```yaml
schedule: "0 3 * * *"
containers:
  - name: tagger
    image: ghcr.io/manuel-rw/docker-repacks/essentia-to-metadata:latest
    env:
      - { name: AUTO, value: "true" }
    volumeMounts:
      - { name: music, mountPath: /music }
```

## Adding a new image

1. Create `images/<name>/Dockerfile` (accept `UPSTREAM_REPO` / `UPSTREAM_REF` build args) and, for one-time run tools, an entrypoint that maps ENVs to CLI args.
2. Add `.github/workflows/<name>.yml` that calls `.github/workflows/_reusable-build.yml` on a schedule and `workflow_dispatch`.
3. List the image in the table above.
