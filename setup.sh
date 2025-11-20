#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

SYSTEM_PYTHON="python3"
if ! command -v python3 >/dev/null 2>&1; then
  SYSTEM_PYTHON="python"
fi

if [ ! -d ".venv" ]; then
  "$SYSTEM_PYTHON" -m venv .venv
fi

PYTHON_BIN="$ROOT_DIR/.venv/bin/python"

export PYTHONUNBUFFERED=1

"$PYTHON_BIN" -m pip install --upgrade pip >/dev/null
if [ -f requirements.txt ]; then
  "$PYTHON_BIN" -m pip install -r requirements.txt
else
  "$PYTHON_BIN" -m pip install Django
fi

"$PYTHON_BIN" manage.py migrate --noinput

"$PYTHON_BIN" manage.py shell <<'PY'
from project.myapp.models import UserProfile

UserProfile.objects.get_or_create(user_id=1, defaults={"nickname": "Cached User"})
PY
