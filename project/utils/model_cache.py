from functools import wraps
from json import dumps, loads

from django.core.cache import caches

MODEL_CACHE_KEY = "my_model:%s"


def my_model_cache(key, section="default", timeout=None):
    """
    Simple model-level cache decorator.

    Fixed implementation: use the configured cache section when writing
    to the cache as well as when reading. Previously this called
    `cache.set(...)` but `cache` was never defined which raised a
    NameError at import time and brought down the entire service.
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
                # Use the same caches[...] object for writes
                caches[section].set(real_key, dumps(data), timeout=timeout)

            return data

        return wrapper2

    return wrapper1
