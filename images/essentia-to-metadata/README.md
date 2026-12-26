# essentia-to-metadata

Repack of [WB2024/Essentia-to-Metadata](https://github.com/WB2024/Essentia-to-Metadata) — intelligent audio analysis and automatic genre/mood tagging using Essentia ML models.

Image: `ghcr.io/manuel-rw/docker-repacks/essentia-to-metadata` (tagged with the upstream commit SHA it was built from, plus `latest`).

## Usage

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

See [SCHEDULING.md](../../SCHEDULING.md) for examples of running this single-run container on an interval (cron, systemd timer, docker loop, Kubernetes CronJob).

## Environment variables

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
