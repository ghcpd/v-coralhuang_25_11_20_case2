from django.http import JsonResponse

from project.myapp.models import UserProfile


def profile_view(request, user_id):
    try:
        profile = UserProfile.objects.get(user_id=user_id)
    except UserProfile.DoesNotExist:
        return JsonResponse({'error': 'not found'}, status=404)

    data = profile.get_profile_data()
    return JsonResponse(data)
