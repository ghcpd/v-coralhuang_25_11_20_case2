#!/usr/bin/env bash
set -euo pipefail

# Setup script for the Django sample app. Idempotent and safe to re-run.
# Installs dependencies and prepares the database.

PYTHON="${PYTHON:-python3}"
# Use a local virtualenv to avoid modifying system packages.
VENV_DIR=".venv"
if [ ! -d "$VENV_DIR" ]; then
  echo "==> Creating virtualenv in $VENV_DIR using $PYTHON"
  $PYTHON -m venv "$VENV_DIR"
fi

# Prefer the venv python if available
if [ -x "${VENV_DIR}/bin/python3" ]; then
  PYTHON="${VENV_DIR}/bin/python3"
fi
PIP="$PYTHON -m pip"
echo "==> Ensuring Django is available (using $PYTHON)"
if $PYTHON -c "import django" >/dev/null 2>&1; then
  echo "Django already available"
else
  echo "Django not found, attempting to install into venv"
  # Attempt to install; if it fails, continue and let downstream errors surface
  if ! $PIP install --upgrade pip setuptools wheel >/dev/null; then
    echo "Warning: failed to upgrade pip inside venv"
  fi
fi
if [ -f requirements.txt ]; then
  $PIP install -r requirements.txt || true
else
  # Install Django; pin to a stable release
  $PIP install "Django>=4.2,<5" || true
fi

echo "==> Creating app migrations and applying them"
${PYTHON} manage.py makemigrations --noinput || true
${PYTHON} manage.py migrate --noinput

echo "==> Setup complete"
