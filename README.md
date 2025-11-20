# Django Cache Decorator Fix

## Overview
This repository contains a minimal Django project that reproduces and fixes a startup crash caused by a buggy cache decorator. The provided `input.json` describes the error scenario, including stack trace, faulty code, and expected behavior.

The crash occurred because the decorator referenced an undefined `cache` symbol (`NameError: name 'cache' is not defined`) during model method caching. The service failed at import time, preventing the Django server from starting.

### Root Cause
- `project/utils/model_cache.py` imported `caches` but called `cache.set(...)`, which was never defined.
- The decorator ran when models were imported at startup, triggering a `NameError` and a 500 error.

### Fix
- Replaced the undefined `cache` reference with the correct Django cache API: `caches[section].set(...)`.
- The decorator now consistently uses the configured cache backend (`section`) for both reads and writes and supports optional `timeout`.

## Project Structure
```
manage.py
project/
  settings.py
  urls.py
  wsgi.py
  utils/model_cache.py   # fixed decorator
  myapp/
    models.py            # UserProfile with cached method
    views.py             # /profile/<user_id>/ endpoint
    urls.py
setup.sh
run.sh
test.sh
Dockerfile
requirements.txt
README.md
input.json               # error description (do not modify)
```

## Scripts
All scripts are idempotent and should be run from the repository root.

### setup.sh
- Creates/uses a local virtual environment at `.venv`
- Installs dependencies
- Applies migrations

```bash
chmod +x setup.sh
./setup.sh  # will create .venv if missing
```

### run.sh
- Starts Django at `0.0.0.0:$PORT` (default 8000)
- Uses `.venv` Python if present
- Writes PID to `/tmp/django_server.pid`
- Waits for `/health/` to respond

```bash
chmod +x run.sh
PORT=8000 ./run.sh
```

### test.sh
- Runs `setup.sh`
- Starts the server
- Seeds a `UserProfile` with `user_id=1`
- Verifies `/health/` and `/profile/1/` twice (cache path)

```bash
chmod +x test.sh
./test.sh
```

## Docker
Build and run tests inside a container:

```bash
docker build -t django-cache-fix .
docker run --rm -p 8000:8000 django-cache-fix
```

The container runs `test.sh` by default and exposes port 8000.

> Tip: To manually activate the virtualenv, run `source .venv/bin/activate` (Linux/macOS) or `.venv\\Scripts\\activate` (Windows PowerShell).

## Reproducing the Bug (Before Fix)
Originally, `project/utils/model_cache.py` used `cache.set(...)` without importing `cache`, causing a `NameError` during module import. Starting the Django server would crash immediately with a 500 error. The updated decorator now uses `caches[section]` for both get and set, resolving the startup crash while preserving caching behavior.

## Notes
- `input.json` is for reference only; do **not** modify it.
- The default cache uses Django's in-memory locmem backend.
