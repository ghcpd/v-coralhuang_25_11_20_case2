import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'project.settings')
django.setup()

from project.myapp.models import UserProfile

UserProfile.objects.get_or_create(user_id=1, defaults={'nickname': 'Alice'})
print('UserProfile ensured')
