#!/usr/bin/env bash
set -e

# Install dependencies
python -m pip install --upgrade pip
python -m pip install Django==4.2

# Run migrations
python manage.py migrate --noinput

# Create initial data if not present
python - <<'PY'
from project.myapp.models import UserProfile
if not UserProfile.objects.filter(user_id=1).exists():
    UserProfile.objects.create(user_id=1, nickname='testuser')
    print('Created initial UserProfile with user_id=1')
else:
    print('Initial UserProfile already exists')
PY

echo "Setup complete"
