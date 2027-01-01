#!/usr/bin/env bash
set -euo pipefail
PIDS_FILE="${CHECKOUT_ARTIFACTS:?}/pids.txt"
if [[ ! -f "$PIDS_FILE" ]]; then
  exit 0
fi
while read -r pid; do
  [[ -n "$pid" ]] || continue
  kill "$pid" 2>/dev/null || true
  pkill -P "$pid" 2>/dev/null || true
done <"$PIDS_FILE"
sleep 0.5
while read -r pid; do
  [[ -n "$pid" ]] || continue
  kill -9 "$pid" 2>/dev/null || true
  pkill -9 -P "$pid" 2>/dev/null || true
done <"$PIDS_FILE"
rm -f "$PIDS_FILE"