#!/usr/bin/env bash
set -euo pipefail

if [ -z "${POCKETBASE_URL:-}" ]; then
  printf 'POCKETBASE_URL is required for release builds.\n' >&2
  exit 1
fi

/workspace/tools/flutter/bin/flutter build apk --release --dart-define="POCKETBASE_URL=${POCKETBASE_URL}"
