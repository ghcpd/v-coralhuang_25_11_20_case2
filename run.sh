#!/usr/bin/env bash
set -euo pipefail

# Start the Django development server in the background and wait until it's responsive.
# Re-runnable and avoids leaving duplicate server processes.

PYTHON="${PYTHON:-python3}"
if [ -x ".venv/bin/python3" ]; then
  PYTHON=".venv/bin/python3"
fi
PORT="${PORT:-8000}"

echo "==> Ensuring no other process is using port ${PORT}"
if command -v lsof >/dev/null 2>&1; then
  PIDS=$(lsof -ti tcp:${PORT} || true)
  if [ -n "$PIDS" ]; then
    echo "Killing processes on port ${PORT}: $PIDS"
    kill -9 $PIDS || true
  fi
fi

echo "==> Starting Django server on 0.0.0.0:${PORT}"
# Use nohup to detach and write logs
nohup ${PYTHON} manage.py runserver 0.0.0.0:${PORT} > /tmp/django_server.log 2>&1 &

SERVER_PID=$!
echo "Started server pid=${SERVER_PID}"

# Wait for server to be ready
echo "Waiting for server to accept connections on port ${PORT}..."
for i in $(seq 1 30); do
  if curl -sS --max-time 1 http://127.0.0.1:${PORT}/ || true; then
    echo "Server is up"
    exit 0
  fi
  sleep 1
done

echo "Server did not become ready in time. Dumping /tmp/django_server.log"
tail -n +1 /tmp/django_server.log || true
exit 1
