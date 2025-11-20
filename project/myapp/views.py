from django.http import HttpResponse, Http404, JsonResponse
from django.views.decorators.http import require_GET

from project.myapp.models import UserProfile


@require_GET
def index(_request):
    """Simple health endpoint for tests."""
    return HttpResponse("OK")


@require_GET
def profile_detail(_request, user_id: int):
    try:
        profile = UserProfile.objects.get(user_id=user_id)
    except UserProfile.DoesNotExist as exc:
        raise Http404("Profile not found") from exc

    return JsonResponse(profile.get_profile_data())
