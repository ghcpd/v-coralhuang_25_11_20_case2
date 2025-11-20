from django.http import JsonResponse, HttpResponseNotFound
from project.myapp.models import UserProfile


def profile_view(request, user_id: int):
    try:
        profile = UserProfile.objects.get(user_id=user_id)
    except UserProfile.DoesNotExist:
        return HttpResponseNotFound(f"UserProfile {user_id} not found")

    data = profile.get_profile_data()
    return JsonResponse(data)


def index(request):
    return JsonResponse({"message": "welcome"})
