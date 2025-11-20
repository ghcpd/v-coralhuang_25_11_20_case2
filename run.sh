#!/usr/bin/env bash
set -euo pipefail

PORT=${PORT:-8000}
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_DIR="${VENV_DIR:-$PROJECT_ROOT/.venv}"
PID_FILE=/tmp/django_server.pid
LOG_FILE=/tmp/django_server.log

cd "$PROJECT_ROOT"

# Pick Python interpreter (prefer project venv)
if [ -n "${PYTHON_BIN:-}" ]; then
  PYTHON_BIN="$PYTHON_BIN"
elif [ -x "$VENV_DIR/bin/python" ]; then
  PYTHON_BIN="$VENV_DIR/bin/python"
elif [ -x "$VENV_DIR/Scripts/python.exe" ]; then
  PYTHON_BIN="$VENV_DIR/Scripts/python.exe"
elif command -v python3 >/dev/null 2>&1; then
  PYTHON_BIN=python3
elif command -v python >/dev/null 2>&1; then
  PYTHON_BIN=python
elif command -v py >/dev/null 2>&1; then
  PYTHON_BIN=py
else
  echo "Python is not installed or not found in PATH." >&2
  exit 1
fi

# Stop existing server if running
if [ -f "$PID_FILE" ]; then
  OLD_PID=$(cat "$PID_FILE")
  if kill -0 "$OLD_PID" 2>/dev/null; then
    echo "Stopping existing Django server (pid $OLD_PID)..."
    kill "$OLD_PID" || true
    for i in {1..30}; do
      if ! kill -0 "$OLD_PID" 2>/dev/null; then
        break
      fi
      sleep 1
    done
  fi
  rm -f "$PID_FILE"
fi

export DJANGO_SETTINGS_MODULE=project.settings

nohup $PYTHON_BIN manage.py runserver 0.0.0.0:$PORT --noreload >"$LOG_FILE" 2>&1 &
SERVER_PID=$!
echo $SERVER_PID > "$PID_FILE"
echo "Started Django server PID $SERVER_PID on port $PORT"

# Wait for server to be reachable
for i in {1..60}; do
  if curl -fsS "http://127.0.0.1:$PORT/health/" >/dev/null 2>&1; then
    echo "Django server is up."
    exit 0
  fi
  sleep 1
  if ! kill -0 "$SERVER_PID" 2>/dev/null; then
    echo "Django server process exited unexpectedly."
    tail -n 50 "$LOG_FILE" || true
    exit 1
  fi
done

echo "Server failed to become ready within timeout."
tail -n 50 "$LOG_FILE" || true
exit 1
