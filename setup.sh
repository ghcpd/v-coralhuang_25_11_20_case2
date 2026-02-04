#!/bin/bash
# setup.sh - Install dependencies and prepare the Django environment

set -e

echo "=== Django Cache Bug Fix - Setup Script ==="
echo "Installing Django and dependencies..."

# Install Django
pip install Django==4.2.0 --quiet

echo "Django installed successfully."

# Run migrations to create database tables
echo "Running database migrations..."
python manage.py migrate --noinput

echo "Creating test user profile..."
python manage.py shell <<EOF
from project.myapp.models import UserProfile
if not UserProfile.objects.filter(user_id=1).exists():
    UserProfile.objects.create(user_id=1, nickname="TestUser")
    print("Test user profile created with user_id=1")
else:
    print("Test user profile already exists")
EOF

echo "=== Setup completed successfully ==="
