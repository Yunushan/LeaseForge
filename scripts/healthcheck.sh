#!/usr/bin/env bash
set -euo pipefail

URL="${1:-http://127.0.0.1:8004/}"
COMMAND="${2:-status-get}"

if ! command -v curl >/dev/null 2>&1; then
  echo "curl not found" >&2
  exit 1
fi

curl -fsS \
  -H 'Content-Type: application/json' \
  -X POST \
  -d "{\"command\":\"${COMMAND}\"}" \
  "$URL"
echo
