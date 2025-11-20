from django.http import JsonResponse, Http404
from project.myapp.models import UserProfile


def profile_view(request, user_id):
    try:
        profile = UserProfile.objects.get(user_id=user_id)
    except UserProfile.DoesNotExist:
        raise Http404("UserProfile not found")

    return JsonResponse(profile.get_profile_data())
