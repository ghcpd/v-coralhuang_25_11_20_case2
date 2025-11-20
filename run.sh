#!/usr/bin/env bash
set -euo pipefail

PORT=${PORT:-8000}

# Kill any existing manage.py runserver
pkill -f "manage.py runserver" || true

# Start the server in the background
nohup python manage.py runserver 0.0.0.0:${PORT} > /tmp/django_server.log 2>&1 &

# Wait until server responds
for i in {1..20}; do
  sleep 0.5
  if curl -s "http://127.0.0.1:${PORT}/" >/dev/null; then
    echo "Server is up"
    exit 0
  fi
done

echo "Server failed to start in time"
exit 1
