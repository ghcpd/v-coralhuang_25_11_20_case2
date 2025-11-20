# Django Cache Decorator Fix

This repository demonstrates and fixes a bug where a cache decorator used in a Django project referenced a non-existing `cache` variable, causing a NameError at import time. The fixed code uses `caches[section]` consistently.

Files added/changed:
- `project/utils/model_cache.py` - fixed decorator to use `caches[section].set(...)`.
- Added minimal Django project and app to reproduce and test.
- `setup.sh`, `run.sh`, `test.sh`, `Dockerfile`, and README.

How to reproduce before the fix:
- Run `setup.sh` and then `run.sh`, then access `/profile/1/`.

How to run:
- Setup: `bash setup.sh`
- Run server: `bash run.sh`
- Test: `bash test.sh`

Docker:
- Build the image: `docker build -t django-cache-fix .`
- Run it: `docker run --rm django-cache-fix`

Bug Fix Summary:
- Root cause: `NameError: name 'cache' is not defined` because `cache.set()` was called but only `caches` was imported.
- Fix: Use `caches[section].set(...)` so different cache sections are supported and the cache is correctly referenced.

