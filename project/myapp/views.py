from django.shortcuts import get_object_or_404
from django.http import JsonResponse

from .models import UserProfile


def profile_view(request, user_id: int):
    profile = get_object_or_404(UserProfile, user_id=user_id)
    data = profile.get_profile_data()
    return JsonResponse(data)
