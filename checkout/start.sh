#!/usr/bin/env bash
set -euo pipefail
: "${CHECKOUT_ARTIFACTS:?}"
: "${PORT:?}"
: "${API_PORT:?}"
: "${LOOP_ROOT:?}"

# shellcheck source=/dev/null
source "${LOOP_ROOT}/scripts/checkout/_lib.sh"

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PIDS="$CHECKOUT_ARTIFACTS/pids.txt"
: >"$PIDS"

record_pid() {
  echo "$1" >>"$PIDS"
}

for p in "$API_PORT" "$PORT"; do
  if port_is_listening "$p"; then
    echo "checkout start: port $p already in use" >&2
    exit 1
  fi
done

# Fast idempotent deps (pipeline runs deps.sh first; this covers bare clones).
if [[ ! -x "$REPO_ROOT/backend/.venv/bin/uvicorn" ]]; then
  python3 -m venv "$REPO_ROOT/backend/.venv"
  "$REPO_ROOT/backend/.venv/bin/pip" install -q -r "$REPO_ROOT/backend/requirements.txt" -r "$REPO_ROOT/backend/requirements-dev.txt"
fi
if [[ ! -x "$REPO_ROOT/frontend/node_modules/.bin/vite" ]]; then
  (cd "$REPO_ROOT/frontend" && (npm ci --no-audit --no-fund 2>/dev/null || npm install --no-audit --no-fund))
fi

export ALLOWED_ORIGINS="http://127.0.0.1:${PORT},http://localhost:${PORT}"
export API_PORT

cd "$REPO_ROOT/backend"
"$REPO_ROOT/backend/.venv/bin/uvicorn" main:app --host 127.0.0.1 --port "$API_PORT" &
record_pid $!
wait_for_port "$API_PORT" 30

cd "$REPO_ROOT/frontend"
"$REPO_ROOT/frontend/node_modules/.bin/vite" --host 127.0.0.1 --port "$PORT" --strictPort &
record_pid $!
wait_for_port "$PORT" 30