from functools import wraps
from json import dumps, loads

from django.core.cache import caches

MODEL_CACHE_KEY = "my_model:%s"


def my_model_cache(key, section="default", timeout=None):
    """
    Simple model-level cache decorator.

    This decorator uses the Django caches API and ensures we reference
    the correct cache instance for the configured section. The previous
    bug called `cache.set(...)` while only `caches` was imported.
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
                # Use the caches object for the given section to write back
                caches[section].set(real_key, dumps(data), timeout=timeout)

            return data

        return wrapper2

    return wrapper1
