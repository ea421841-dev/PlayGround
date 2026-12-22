#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$PROJECT_DIR"

run_timed() {
  /usr/bin/time -p "$@"
}

: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an evidence directory outside the project}"

RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"
if [[ ! -f "$RUNTIME_DIR/scripts/default-capture.mjs" ]]; then
  echo "Capture runtime is unavailable: $RUNTIME_DIR/scripts/default-capture.mjs" >&2
  exit 75
fi

CAPTURE_DIR="$(run_timed realpath -m -- "$CAPTURE_DIR")"
case "$CAPTURE_DIR/" in
  "$PROJECT_DIR/"*) echo "Capture output must be outside the project: $CAPTURE_DIR" >&2; exit 1 ;;
esac

run_timed mkdir -p "$CAPTURE_DIR"
CAPTURE_READY_SELECTOR='#world' CAPTURE_STRICT=1 run_timed node "$RUNTIME_DIR/scripts/default-capture.mjs"
run_timed test -s "$CAPTURE_DIR/final-desktop.png"
run_timed test -s "$CAPTURE_DIR/final-mobile.png"
