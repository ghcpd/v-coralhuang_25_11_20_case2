#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_DIR="${VENV_DIR:-$PROJECT_ROOT/.venv}"

# Resolve a Python executable
resolve_python() {
	if command -v python3 >/dev/null 2>&1; then
		echo python3
	elif command -v python >/dev/null 2>&1; then
		echo python
	elif command -v py >/dev/null 2>&1; then
		echo py
	else
		echo ""; return 1
	fi
}

# Create venv if needed
if [ -z "${PYTHON_BIN:-}" ]; then
	if [ -x "$VENV_DIR/bin/python" ]; then
		PYTHON_BIN="$VENV_DIR/bin/python"
	elif [ -x "$VENV_DIR/Scripts/python.exe" ]; then
		PYTHON_BIN="$VENV_DIR/Scripts/python.exe"
	else
		BASE_PYTHON=$(resolve_python) || { echo "Python is not installed or not found in PATH." >&2; exit 1; }
		echo "[setup] Creating virtual environment at $VENV_DIR..."
		$BASE_PYTHON -m venv "$VENV_DIR"
		if [ -x "$VENV_DIR/bin/python" ]; then
			PYTHON_BIN="$VENV_DIR/bin/python"
		else
			PYTHON_BIN="$VENV_DIR/Scripts/python.exe"
		fi
	fi
fi

cd "$PROJECT_ROOT"

echo "[setup] Using Python: $PYTHON_BIN"

# Install dependencies (idempotent)
$PYTHON_BIN -m pip install --upgrade pip >/dev/null
$PYTHON_BIN -m pip install -r requirements.txt >/dev/null

# Apply migrations
export DJANGO_SETTINGS_MODULE=project.settings
$PYTHON_BIN manage.py migrate --noinput

echo "[setup] Setup completed successfully."
