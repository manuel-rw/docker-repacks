#!/usr/bin/env bash
# One-time run tool: every CLI argument of tag_music.py is exposed as an
# environment variable. Extra CLI args passed to `docker run` are appended
# as-is, so both styles can be mixed.
set -euo pipefail

args=(--model-dir "${MODEL_DIR:-/app/essentia_models}")

if [ "${AUTO:-true}" = "true" ]; then args+=(--auto); fi
if [ "${SINGLE_FILE:-false}" = "true" ]; then args+=(--single-file); fi
if [ -n "${GENRES:-}" ]; then args+=(--genres "${GENRES}"); fi
if [ -n "${GENRE_THRESHOLD:-}" ]; then args+=(--genre-threshold "${GENRE_THRESHOLD}"); fi
if [ -n "${GENRE_FORMAT:-}" ]; then args+=(--genre-format "${GENRE_FORMAT}"); fi
if [ "${NO_GENRES:-false}" = "true" ]; then args+=(--no-genres); fi
if [ "${NO_MOODS:-false}" = "true" ]; then args+=(--no-moods); fi
if [ -n "${MOOD_THRESHOLD:-}" ]; then args+=(--mood-threshold "${MOOD_THRESHOLD}"); fi
if [ "${DRY_RUN:-false}" = "true" ]; then args+=(--dry-run); fi
if [ "${NO_CONFIDENCE_TAGS:-false}" = "true" ]; then args+=(--no-confidence-tags); fi
if [ "${OVERWRITE:-false}" = "true" ]; then args+=(--overwrite); fi
if [ "${QUIET:-false}" = "true" ]; then args+=(--quiet); fi
if [ -n "${LOG_DIR:-}" ]; then args+=(--log-dir "${LOG_DIR}"); fi
if [ -n "${LIBRARY:-}" ]; then args+=(--library "${LIBRARY}"); fi

exec python /app/docker-entrypoint.py "${args[@]}" "${MUSIC_PATH:-/music}" "$@"
