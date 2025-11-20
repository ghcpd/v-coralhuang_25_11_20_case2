# Bug Fix Summary

## Bug Overview
- **ID**: django_cache_nameerror
- **Title**: Django Cache Decorator Causes Service Crash on Startup
- **Severity**: High
- **Category**: Crash/Exception

## Root Cause Analysis

### The Problem
The cache decorator in `project/utils/model_cache.py` contained a critical bug on line 28:

```python
cache.set(real_key, dumps(data), timeout=timeout)
```

### Why It Failed
1. The module imported `caches` (plural) from `django.core.cache`:
   ```python
   from django.core.cache import caches
   ```

2. However, the code referenced `cache` (singular) which was never defined
3. This caused: `NameError: name 'cache' is not defined`

### Why It Crashed the Service
- The decorator is applied to model methods at **import time** using `@my_model_cache`
- When Django starts, it imports the models module
- The models module imports the decorator
- The undefined `cache` variable causes a NameError during import
- This prevents Django from starting, resulting in HTTP 500 errors

## The Fix

### Changed Line 28 in `project/utils/model_cache.py`

**Before (Buggy):**
```python
cache.set(real_key, dumps(data), timeout=timeout)
```

**After (Fixed):**
```python
caches[section].set(real_key, dumps(data), timeout=timeout)
```

### Why This Fix Works
- Uses the correct `caches` dictionary imported at the top of the file
- Accesses the specific cache backend using `caches[section]`
- Maintains support for different cache sections (e.g., "default", "redis", etc.)
- Preserves the timeout parameter functionality
- Maintains backward compatibility with all existing uses of the decorator

## Testing Results

All tests passed successfully:

### Test 1: Cache Decorator Functionality
✓ Cache decorator works without NameError
✓ Profile data retrieved successfully

### Test 2: Cache Hit Verification
✓ Cache hit works correctly on subsequent calls
✓ Data is properly serialized and deserialized

### Test 3: Code Verification
✓ Code correctly uses `caches[section].set()`
✓ Buggy `cache.set()` has been removed

## Files Modified
- `project/utils/model_cache.py` (Line 28: Fixed cache reference)

## Files Created
- Complete Django project structure
- `manage.py` - Django management script
- `project/settings.py` - Django configuration
- `project/urls.py` - URL routing
- `project/wsgi.py` - WSGI application
- `project/myapp/models.py` - UserProfile model with cached method
- `project/myapp/views.py` - Profile view endpoint
- `setup.sh` - Environment setup script (Linux/Mac)
- `run.sh` - Django server startup script (Linux/Mac)
- `test.sh` - Functional test script (Linux/Mac)
- `test.ps1` - Functional test script (Windows PowerShell)
- `Dockerfile` - Container image for testing
- `requirements.txt` - Python dependencies
- `README.md` - Comprehensive documentation
- `.gitignore` - Git ignore rules

## Verification Steps Performed

1. ✓ Installed Django 4.2.0 in virtual environment
2. ✓ Ran database migrations successfully
3. ✓ Created test user profile (user_id=1)
4. ✓ Verified cache decorator works without NameError
5. ✓ Verified caching behavior works correctly
6. ✓ Confirmed the fix is present in the code
7. ✓ All functional tests pass

## Intended Behavior Preserved

The fix maintains all intended functionality:
- ✓ Supports different cache sections via the `section` parameter
- ✓ Supports custom timeout configuration
- ✓ Properly serializes data using JSON
- ✓ Properly deserializes cached data
- ✓ Returns cached data on cache hit
- ✓ Calls original function on cache miss
- ✓ Stores result in cache after cache miss

## Key Learnings

1. **Import-time vs Runtime**: Decorators are evaluated at import time, not runtime
2. **Django Cache API**: Use `caches[name]` to access named cache backends
3. **Variable Names Matter**: `cache` vs `caches` - small difference, big impact
4. **Testing Importance**: Real execution tests catch issues that unit tests might miss

## How to Run

### On Windows (PowerShell)
```powershell
# Install dependencies
pip install Django==4.2.0

# Run migrations
python manage.py migrate

# Create test data
python manage.py shell
>>> from project.myapp.models import UserProfile
>>> UserProfile.objects.create(user_id=1, nickname="TestUser")
>>> exit()

# Run tests
powershell -ExecutionPolicy Bypass -File test.ps1
```

### On Linux/Mac (Bash)
```bash
# Setup environment
bash setup.sh

# Start server
bash run.sh

# Run tests
bash test.sh
```

### With Docker
```bash
# Build and run
docker build -t django-cache-fix .
docker run --rm django-cache-fix
```

## Conclusion

The bug has been successfully fixed. The Django service now starts correctly and the cache decorator functions as intended. All tests pass and the fix has been verified through real execution.
