from django.http import JsonResponse, HttpResponse
from project.myapp.models import UserProfile


def profile_view(request, user_id):
    """
    View that retrieves a user profile and returns cached data.
    """
    try:
        profile = UserProfile.objects.get(user_id=user_id)
        data = profile.get_profile_data()
        return JsonResponse(data)
    except UserProfile.DoesNotExist:
        return HttpResponse("Profile not found", status=404)
