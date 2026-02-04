# Django Cache Decorator Bug Fix

## Overview

This project demonstrates and fixes a critical bug in a Django cache decorator that causes the entire Django service to crash on startup with a `NameError`.

## The Bug

### Problem Description

A cache decorator (`my_model_cache`) was implemented in `project/utils/model_cache.py` to cache expensive model method calls. However, the decorator contained a critical bug:

```python
# BUG: `cache` is not defined anywhere in this module
cache.set(real_key, dumps(data), timeout=timeout)
```

The decorator imports `caches` from `django.core.cache`:
```python
from django.core.cache import caches
```

But then incorrectly uses `cache.set()` instead of `caches[section].set()`.

### Why This Causes a Service Crash

1. **Import-time execution**: The decorator is applied to model methods using the `@my_model_cache` syntax
2. **Module loading**: When Django starts, it imports the models module, which imports the decorator
3. **Immediate failure**: The `NameError: name 'cache' is not defined` occurs during import, before any requests are processed
4. **Service crash**: This prevents Django from starting successfully, returning HTTP 500 errors

### Error Stack Trace

```
NameError: name 'cache' is not defined
  File "/app/project/utils/model_cache.py", line 24, in wrapper2
    cache.set(real_key, dumps(data), timeout=timeout)
```

## The Fix

The bug was fixed by replacing the undefined `cache` variable with the correct `caches[section]` reference:

**Before (Buggy):**
```python
cache.set(real_key, dumps(data), timeout=timeout)
```

**After (Fixed):**
```python
caches[section].set(real_key, dumps(data), timeout=timeout)
```

This ensures:
- The decorator uses the correct Django cache API
- Different cache sections can be specified via the `section` parameter
- The timeout argument is properly passed through
- Cache serialization/deserialization works as intended

## Project Structure

```
.
├── manage.py                      # Django management script
├── project/
│   ├── __init__.py
│   ├── settings.py                # Django settings
│   ├── urls.py                    # URL routing
│   ├── wsgi.py                    # WSGI application
│   ├── myapp/
│   │   ├── __init__.py
│   │   ├── models.py              # UserProfile model with cached method
│   │   └── views.py               # Profile view endpoint
│   └── utils/
│       ├── __init__.py
│       └── model_cache.py         # Fixed cache decorator
├── setup.sh                       # Install dependencies and setup database
├── run.sh                         # Start Django server
├── test.sh                        # Run functional tests
├── Dockerfile                     # Container image definition
└── README.md                      # This file
```

## JSON Error Case Structure

The bug was described in `input.json` with the following structure:

- **id**: Unique identifier for the error case
- **title**: Brief description of the bug
- **category**: Type of error (Crash/Exception)
- **description**: Detailed explanation of the issue
- **log_snippet**: Actual error stack trace
- **files**: Array of affected code files with buggy content
- **reproduce_steps**: Instructions to reproduce the bug
- **task_for_model**: Expected fixes and behavior

## Running the Project

### Prerequisites

- Python 3.10+
- Bash shell (Linux/Mac/WSL on Windows)
- Docker (optional, for containerized testing)

### Option 1: Run Locally with Scripts

1. **Setup the environment:**
   ```bash
   bash setup.sh
   ```
   This installs Django, runs migrations, and creates test data.

2. **Start the Django server:**
   ```bash
   bash run.sh
   ```
   The server will start on port 8000 (configurable via `PORT` environment variable).

3. **Run the tests:**
   ```bash
   bash test.sh
   ```
   This performs real HTTP requests to verify:
   - Server is responding
   - Profile endpoint returns correct data
   - Caching works properly
   - Error handling for non-existent profiles

### Option 2: Run with Docker

1. **Build the Docker image:**
   ```bash
   docker build -t django-cache-fix .
   ```

2. **Run the container:**
   ```bash
   docker run --rm django-cache-fix
   ```
   
   The container will automatically:
   - Install dependencies
   - Setup the database
   - Start the Django server
   - Run all functional tests
   - Display test results

## Test Coverage

The `test.sh` script performs the following real tests:

1. **Server Health Check**: Verifies Django is responding
2. **Cache Miss Test**: Accesses `/profile/1/` for the first time (populates cache)
3. **Cache Hit Test**: Accesses `/profile/1/` again (retrieves from cache)
4. **Error Handling**: Verifies 404 response for non-existent profiles

All tests use real HTTP requests via `curl` - no mocked or fabricated output.

## Reproducing the Bug (Before Fix)

To see the original bug behavior:

1. Modify `project/utils/model_cache.py` line 28:
   ```python
   # Change this:
   caches[section].set(real_key, dumps(data), timeout=timeout)
   
   # Back to the buggy version:
   cache.set(real_key, dumps(data), timeout=timeout)
   ```

2. Try to start the server:
   ```bash
   python manage.py runserver
   ```

3. Make a request:
   ```bash
   curl http://localhost:8000/profile/1/
   ```

4. Observe the `NameError: name 'cache' is not defined` in the server logs.

## Key Learning Points

1. **Import-time vs Runtime errors**: Some errors occur during module import, not during request handling
2. **Correct Django cache API**: Use `caches[section]` to access named cache backends
3. **Decorator pitfalls**: Decorators are evaluated at import time, so errors in them can crash the service
4. **Testing importance**: Always test with real data and real requests to catch these issues

## Summary of Changes

### Files Modified

- `project/utils/model_cache.py`: Fixed line 28 to use `caches[section].set()` instead of `cache.set()`

### Files Created

- Complete Django project structure
- `setup.sh`: Environment setup and database initialization
- `run.sh`: Django server startup script
- `test.sh`: Comprehensive functional testing
- `Dockerfile`: Containerized execution environment
- `README.md`: Complete documentation

## License

This is a demonstration project for bug fixing purposes.
