from functools import wraps
from json import dumps, loads

from django.core.cache import caches

MODEL_CACHE_KEY = "my_model:%s"


def my_model_cache(key, section="default", timeout=None):
    """
    Simple model-level cache decorator which caches function results in the
    configured Django cache backend section. The original buggy implementation
    referenced `cache.set(...)` which raised NameError because `cache` wasn't
    defined. Use `caches[section].set(...)` instead to support multiple sections.
    """
    def wrapper1(func):
        @wraps(func)
        def wrapper2(*args, **kwargs):
            real_key = "%s:%s" % (MODEL_CACHE_KEY % key, ":".join(map(str, args)))

            # Read from the configured cache section
            serialized_data = caches[section].get(real_key)
            if serialized_data:
                data = loads(serialized_data)
            else:
                # Cache miss: call the original function
                data = func(*args, **kwargs)
                # Fixed: Use caches[section].set rather than undefined `cache.set`.
                caches[section].set(real_key, dumps(data), timeout=timeout)

            return data

        return wrapper2

    return wrapper1
