#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

PORT="${PORT:-8000}"

cleanup() {
  if [ -f server.pid ]; then
    PID="$(cat server.pid)"
    if ps -p "$PID" >/dev/null 2>&1; then
      kill "$PID" >/dev/null 2>&1 || true
      sleep 1
      if ps -p "$PID" >/dev/null 2>&1; then
        kill -9 "$PID" >/dev/null 2>&1 || true
      fi
    fi
    rm -f server.pid
  fi
}
trap cleanup EXIT

bash setup.sh
bash run.sh

curl -fsS "http://127.0.0.1:${PORT}/" >/tmp/profile_health_check.txt
curl -fsS "http://127.0.0.1:${PORT}/profile/1/" >/tmp/profile_endpoint.json

echo "Health endpoint response:"
cat /tmp/profile_health_check.txt
echo
echo "Profile endpoint response:"
cat /tmp/profile_endpoint.json
echo
