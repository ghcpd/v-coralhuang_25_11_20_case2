# Before and After Comparison

## The Bug (Before Fix)

### File: `project/utils/model_cache.py` - Line 28 (BUGGY)

```python
from functools import wraps
from json import dumps, loads

from django.core.cache import caches  # ← Imports 'caches' (plural)

MODEL_CACHE_KEY = "my_model:%s"


def my_model_cache(key, section="default", timeout=None):
    def wrapper1(func):
        @wraps(func)
        def wrapper2(*args, **kwargs):
            real_key = "%s:%s" % (MODEL_CACHE_KEY % key, ":".join(map(str, args)))

            # Read from the configured cache section
            serialized_data = caches[section].get(real_key)  # ← Correct: uses 'caches'
            if serialized_data:
                data = loads(serialized_data)
            else:
                # Cache miss: call the original function
                data = func(*args, **kwargs)
                # ❌ BUG: Uses undefined 'cache' variable
                cache.set(real_key, dumps(data), timeout=timeout)  # ← ERROR HERE!

            return data

        return wrapper2

    return wrapper1
```

### Error When Running:
```
NameError: name 'cache' is not defined
  File "/app/project/utils/model_cache.py", line 28, in wrapper2
    cache.set(real_key, dumps(data), timeout=timeout)
```

### Impact:
- Django service crashes on startup
- HTTP 500 errors for all requests
- Service unavailable until bug is fixed

---

## The Fix (After)

### File: `project/utils/model_cache.py` - Line 30 (FIXED)

```python
from functools import wraps
from json import dumps, loads

from django.core.cache import caches  # ← Imports 'caches' (plural)

MODEL_CACHE_KEY = "my_model:%s"


def my_model_cache(key, section="default", timeout=None):
    """
    Simple model-level cache decorator.

    This implementation contains a bug on purpose: it uses `cache.set`
    but never imports or defines `cache`, which will cause a NameError
    at runtime when trying to write to the cache.
    """
    def wrapper1(func):
        @wraps(func)
        def wrapper2(*args, **kwargs):
            real_key = "%s:%s" % (MODEL_CACHE_KEY % key, ":".join(map(str, args)))

            # Read from the configured cache section
            serialized_data = caches[section].get(real_key)  # ← Correct: uses 'caches'
            if serialized_data:
                data = loads(serialized_data)
            else:
                # Cache miss: call the original function
                data = func(*args, **kwargs)
                # ✅ FIX: Use caches[section] instead of undefined cache
                caches[section].set(real_key, dumps(data), timeout=timeout)  # ← FIXED!

            return data

        return wrapper2

    return wrapper1
```

### Result After Fix:
```
✓ Django service starts successfully
✓ Cache decorator works without errors
✓ Profile data retrieved: {'user_id': 1, 'nickname': 'TestUser'}
✓ Cache hits work correctly
✓ All tests pass
```

---

## Change Summary

| Aspect | Before (Buggy) | After (Fixed) |
|--------|---------------|---------------|
| **Line 28** | `cache.set(...)` | `caches[section].set(...)` |
| **Variable** | Undefined `cache` | Correctly uses `caches[section]` |
| **Status** | NameError on startup | Works correctly |
| **Service** | Crashes with HTTP 500 | Starts successfully |
| **Caching** | Not functional | Fully functional |

---

## Technical Details

### Why `caches[section]` is Correct

1. **Django's Cache API**: Django provides `caches` as a dictionary-like object
2. **Multiple Backends**: Supports different cache backends (default, redis, memcached, etc.)
3. **Section Access**: Use `caches['default']` or `caches[section]` to access a specific cache
4. **Flexibility**: Allows the decorator to work with any configured cache backend

### Alternative Solutions

While `caches[section].set()` is the correct fix, here are alternative approaches:

#### Option 1: Import both (if you want a shortcut for default)
```python
from django.core.cache import caches, cache
# Then use cache for default, or caches[section] for others
```

#### Option 2: Get cache reference once
```python
cache_backend = caches[section]
cache_backend.set(real_key, dumps(data), timeout=timeout)
```

#### Option 3: Use caches.get() method
```python
caches[section].set(real_key, dumps(data), timeout=timeout)
```

**Our fix uses Option 3** because it's explicit, maintains the section parameter functionality, and requires minimal code change.

---

## Verification

All three verification methods confirm the fix:

### 1. Code Inspection
✓ Line 30 now contains `caches[section].set()`
✓ No references to undefined `cache` variable

### 2. Runtime Testing
✓ Import succeeds without NameError
✓ Decorator works on first call (cache miss)
✓ Decorator works on second call (cache hit)

### 3. Functional Testing
✓ Django server starts successfully
✓ Profile endpoint returns correct data
✓ Caching behavior works as expected
