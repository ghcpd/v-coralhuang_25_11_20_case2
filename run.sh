#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

PORT="${PORT:-8000}"
PYTHON_BIN="$ROOT_DIR/.venv/bin/python"
if [ ! -x "$PYTHON_BIN" ]; then
  if command -v python3 >/dev/null 2>&1; then
    PYTHON_BIN="python3"
  else
    PYTHON_BIN="python"
  fi
fi

if [ -f server.pid ]; then
  OLD_PID="$(cat server.pid)"
  if ps -p "$OLD_PID" >/dev/null 2>&1; then
    kill "$OLD_PID" >/dev/null 2>&1 || true
    sleep 1
    if ps -p "$OLD_PID" >/dev/null 2>&1; then
      kill -9 "$OLD_PID" >/dev/null 2>&1 || true
    fi
  fi
  rm -f server.pid
fi

nohup "$PYTHON_BIN" manage.py runserver "0.0.0.0:${PORT}" > /tmp/django_server.log 2>&1 &
SERVER_PID=$!
echo "$SERVER_PID" > server.pid

for _ in {1..30}; do
  if ! ps -p "$SERVER_PID" >/dev/null 2>&1; then
    echo "Django server exited unexpectedly" >&2
    exit 1
  fi

  if curl -fsS "http://127.0.0.1:${PORT}/" >/dev/null 2>&1; then
    exit 0
  fi
  sleep 1
done

echo "Timed out waiting for Django server on port ${PORT}" >&2
exit 1
