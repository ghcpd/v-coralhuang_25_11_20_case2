#!/usr/bin/env bash
set -euo pipefail

# Install dependencies
python -m pip install --upgrade pip
pip install -r requirements.txt

# Prepare database and migrations
python manage.py makemigrations --noinput || true
python manage.py migrate --noinput

# Create a default UserProfile instance if it doesn't exist
python - <<'PY'
from django.conf import settings
from django import setup as django_setup
django_setup()
from project.myapp.models import UserProfile
if not UserProfile.objects.filter(user_id=1).exists():
    UserProfile.objects.create(user_id=1, nickname='Alice')
print('UserProfile(1) ensured')
PY
