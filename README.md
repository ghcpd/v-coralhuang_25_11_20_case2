## Django Cache Decorator Bugfix

This repository recreates the failure described in `input.json`: a small Django app where the `project/utils/model_cache.py` decorator raised `NameError: name 'cache' is not defined`, crashing the server during import. The JSON file documents the error scenario and contains the original buggy snippets for `model_cache.py` and `project/myapp/models.py`.

### Bug Summary
- **Root cause**: the decorator wrote to `cache.set(...)` despite only importing `caches` from Django. Import-time execution triggered a `NameError`, preventing Django from booting.
- **Fix**: always write through the configured cache section via `caches[section].set(...)` (and treat cached empty payloads correctly by checking `is not None`). The decorator still respects cache sections and accepts a timeout.

### Repository Layout
- `project/` – Django project with `project.myapp` app exposing `/` and `/profile/<user_id>/`.
- `project/utils/model_cache.py` – corrected model cache decorator.
- `manage.py` – Django entry point.
- `setup.sh`, `run.sh`, `test.sh` – automation scripts (see below).
- `Dockerfile` – container workflow that runs the tests.

### Setup
```bash
bash setup.sh
```
Installs Python dependencies (Django), applies migrations, and seeds a `UserProfile` with `user_id=1` for testing.

### Run
```bash
bash run.sh
```
Exports `PORT=${PORT:-8000}`, restarts any prior dev server, launches `python manage.py runserver 0.0.0.0:$PORT` under `nohup`, and waits until `http://127.0.0.1:$PORT/` is reachable.

### Test
```bash
bash test.sh
```
Runs `setup.sh`, starts the server via `run.sh`, and uses `curl` to verify both `/` and `/profile/1/` return HTTP 200 responses (printing their bodies). The script always stops the server afterward.

### Docker
```bash
docker build -t django-cache-fix .
docker run --rm -p 8000:8000 django-cache-fix
```
The Dockerfile installs dependencies, executes `setup.sh`, and runs `test.sh` at container start to ensure the stack is healthy.

### Reproducing the Original Crash (optional)
If you revert `project/utils/model_cache.py` to the JSON-provided buggy variant (`cache.set`), Django will raise a `NameError` on import when `UserProfile` loads, matching the stack trace in `input.json`.
