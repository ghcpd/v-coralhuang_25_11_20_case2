# Django cache decorator bugfix exercise

This small Django project demonstrates and fixes a bug in a model-level cache decorator.

Purpose
- Provide a minimal Django app that exposes an endpoint /profile/<user_id>/ which returns JSON from UserProfile.get_profile_data().
- The original bug in `project/utils/model_cache.py` used an undefined `cache` variable when writing to the cache, causing a NameError at import time and crashing the service.

What was fixed
- Replaced the undefined `cache.set(...)` call with `caches[section].set(...)` so the decorator uses the same configured cache section for reads and writes.

Repository contents
- project/: Django app and settings
- setup.sh: Installs dependencies and runs migrations (idempotent)
- run.sh: Starts the Django development server in the background and waits for it to be ready
- test.sh: Runs setup, ensures data exists, starts server and performs HTTP checks against /profile/1/
- Dockerfile: Builds an image and runs the tests inside the container

How to run locally
1. Make scripts executable: chmod +x setup.sh run.sh test.sh
2. Run ./setup.sh
3. Start the server: ./run.sh
4. Create a test user and test with curl or run ./test.sh

How to run in Docker
1. docker build -t django-cache-fix .
2. docker run --rm django-cache-fix

Notes
- The bug came from using an undefined name `cache` in `project/utils/model_cache.py`. Because decorators are evaluated at import time, this NameError could crash the service during startup. The fix uses `caches[section]` consistently, preserving multi-section support and timeout behavior.
