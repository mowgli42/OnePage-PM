#!/usr/bin/env bash
set -euo pipefail
: "${PORT:?}"
: "${API_PORT:?}"

health="$(curl -fsS "http://127.0.0.1:${API_PORT}/health")"
echo "$health" | grep -q '"status"[[:space:]]*:[[:space:]]*"ok"'

html="$(curl -fsS "http://127.0.0.1:${PORT}/")"
echo "$html" | grep -q 'Project Management'

todos="$(curl -fsS "http://127.0.0.1:${PORT}/_/backend/todos")"
echo "$todos" | grep -q '"title"'

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT/backend"
"$REPO_ROOT/backend/.venv/bin/pytest" tests/ -q --tb=line