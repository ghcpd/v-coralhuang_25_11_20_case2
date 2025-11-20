# Django Model Cache Crash Fix Demo

This repository demonstrates a fix for a bug where a Django cache decorator used an undefined `cache` variable leading to a NameError on application startup.

## Purpose
A decorator `my_model_cache` (intended to cache model method results) was defined in `project/utils/model_cache.py`. The original implementation called `cache.set(...)` but never imported `cache`, which caused a `NameError` at module import time, crashing the Django application.

## What was fixed
- Replaced the use of undefined `cache.set(...)` with `caches[section].set(...)` from `django.core.cache`.
- Preserved section-based cache support and optional timeout behavior.

## Project Structure
- `project/` - Django project
  - `myapp/` - minimal Django app with `UserProfile` model and view
  - `utils/model_cache.py` - decorator for caching (fixed)
- `manage.py` - Django management entry
- `setup.sh` - installs dependencies and prepares DB
- `run.sh` - starts Django dev server
- `test.sh` - runs basic HTTP functional test
- `Dockerfile` - Docker image to build and run test
- `requirements.txt` - Python dependencies

## How to run locally
1. Ensure Python 3.11+ and pip are installed.
2. Make scripts executable: `chmod +x setup.sh run.sh test.sh`.
3. Run `./test.sh` which will set up the DB, create a sample `UserProfile` (user_id=1), start the server, and test `/profile/1/`.

## How to build and run Docker image

To build:

    docker build -t django-cache-fix .

To run the tests inside container:

    docker run --rm django-cache-fix

## Reproducing the original bug
If you revert `project/utils/model_cache.py` to call `cache.set(...)` (without importing `cache`), Django will raise a `NameError` at import time when the module is imported by `project/myapp/models.py`, preventing the server from starting.

## Notes
- The fix ensures cache operations use the selected cache `section` and preserve the `timeout` argument.
- For production, configure caches properly in Django settings.
