#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$PROJECT_DIR"

run_timed() {
  /usr/bin/time -p "$@"
}

# This game is plain HTML/CSS/JS with no package manifest or build step.
# If a package manifest is added later, install its dependencies before serving.
if [[ -f package.json ]]; then
  run_timed npm install --no-audit --no-fund
fi

STATIC_DIR="$PROJECT_DIR"
[[ -f "$STATIC_DIR/index.html" ]] || { echo "Missing static entry point: $STATIC_DIR/index.html" >&2; exit 1; }

OPENCODE_WEB_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
export OPENCODE_WEB_DIR
run_timed mkdir -p "$OPENCODE_WEB_DIR"
run_timed node -e 'const fs=require("node:fs"); const path=require("node:path"); const output={project:process.argv[1],directory:process.argv[2]}; fs.writeFileSync(path.join(process.env.OPENCODE_WEB_DIR,"deployment-output.json"),JSON.stringify(output)+"\n")' "$PROJECT_DIR" "$STATIC_DIR"

export PORT="${PORT:-3000}"
echo "Serving Urban Life RP on port $PORT from $STATIC_DIR"
run_timed node "$PROJECT_DIR/server.js"
