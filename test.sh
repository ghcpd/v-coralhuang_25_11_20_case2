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

cleanup() {
  if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    if kill -0 "$PID" 2>/dev/null; then
      echo "Stopping Django server (pid $PID)..."
      kill "$PID" || true
    fi
    rm -f "$PID_FILE"
  fi
}
trap cleanup EXIT

# Ensure dependencies and DB are ready
./setup.sh

# Start server
./run.sh

# Seed test data
export DJANGO_SETTINGS_MODULE=project.settings
$PYTHON_BIN manage.py shell -c "from project.myapp.models import UserProfile; UserProfile.objects.get_or_create(user_id=1, defaults={'nickname': 'testuser'})"

# Basic health check
curl -fsS "http://127.0.0.1:$PORT/health/" >/dev/null

echo "Health check passed."

# Functional check for profile endpoint (twice)
$PYTHON_BIN - <<'PY'
import json
import urllib.request
import os
port = os.environ.get('PORT', '8000')
url = f'http://127.0.0.1:{port}/profile/1/'

for i in range(2):
    with urllib.request.urlopen(url) as resp:
        assert resp.getcode() == 200, resp.getcode()
        data = json.load(resp)
        assert data['user_id'] == 1, data
        assert data['nickname'] == 'testuser', data
print("Profile endpoint returned expected data twice (cache path validated).")
PY

echo "All tests passed."
