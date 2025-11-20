from project.myapp.models import UserProfile

if not UserProfile.objects.filter(user_id=1).exists():
    UserProfile.objects.create(user_id=1, nickname='testuser')
    print('Created initial UserProfile with user_id=1')
else:
    print('Initial UserProfile already exists')
