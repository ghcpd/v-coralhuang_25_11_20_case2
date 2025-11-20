#!/usr/bin/env bash
set -euo pipefail

PYTHON="${PYTHON:-python3}"
if [ -x ".venv/bin/python3" ]; then
  PYTHON=".venv/bin/python3"
fi
PORT="${PORT:-8000}"

echo "==> Running setup"
./setup.sh

echo "==> Starting server (if not running)"
./run.sh

echo "==> Ensuring test data exists"
# Create a UserProfile with user_id=1 if it doesn't exist
${PYTHON} - <<PY
from project.myapp.models import UserProfile
if not UserProfile.objects.filter(user_id=1).exists():
    UserProfile.objects.create(user_id=1, nickname='alice')
    print('Created UserProfile user_id=1')
else:
    print('UserProfile user_id=1 already exists')
PY

echo "==> Hitting profile endpoint"
HTTP_CODE=$(curl -s -o /tmp/profile_response.json -w "%{http_code}" http://127.0.0.1:${PORT}/profile/1/ || true)
echo "Response HTTP code: ${HTTP_CODE}"
if [ "${HTTP_CODE}" != "200" ]; then
  echo "ERROR: expected 200 OK but got ${HTTP_CODE}"
  echo "Response body:"; cat /tmp/profile_response.json || true
  exit 1
fi

echo "Response body:"; cat /tmp/profile_response.json

echo "All checks passed"
