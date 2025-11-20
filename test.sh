#!/usr/bin/env bash
set -euo pipefail

# Start environment
./setup.sh
./run.sh

PORT=${PORT:-8000}

# Basic check for root
STATUS=$(curl -s -o /dev/null -w "%{http_code}" "http://127.0.0.1:${PORT}/profile/1/")
if [ "$STATUS" -ne 200 ]; then
  echo "Expected 200, got $STATUS" >&2
  echo "---/tmp/django_server.log---" >&2
  tail -n 200 /tmp/django_server.log >&2 || true
  exit 2
fi

echo "Profile endpoint returned 200 OK"

# Check the content
RESPONSE=$(curl -s "http://127.0.0.1:${PORT}/profile/1/")
if echo "$RESPONSE" | grep -q 'Alice'; then
  echo "Returned expected content"
else
  echo "Unexpected response: $RESPONSE" >&2
  exit 3
fi

# End: Kill background server
pkill -f "manage.py runserver" || true

exit 0
