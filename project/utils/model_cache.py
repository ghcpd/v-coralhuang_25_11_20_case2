from functools import wraps
from json import dumps, loads

from django.core.cache import caches

MODEL_CACHE_KEY = "my_model:%s"


def my_model_cache(key, section="default", timeout=None):
    """
    Simple model-level cache decorator.

    Fixed implementation to use the configured cache section via `caches[section]`
    for both get and set operations. Supports custom cache sections and timeout.
    """

    def wrapper1(func):
        @wraps(func)
        def wrapper2(*args, **kwargs):
            real_key = "%s:%s" % (MODEL_CACHE_KEY % key, ":".join(map(str, args)))

            # Read from the configured cache section
            cache_backend = caches[section]
            serialized_data = cache_backend.get(real_key)
            if serialized_data:
                data = loads(serialized_data)
            else:
                # Cache miss: call the original function
                data = func(*args, **kwargs)
                # Write to the same cache section
                cache_backend.set(real_key, dumps(data), timeout=timeout)

            return data

        return wrapper2

    return wrapper1
