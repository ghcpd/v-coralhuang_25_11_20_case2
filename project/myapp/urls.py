from django.urls import path

from project.myapp.views import profile_view


urlpatterns = [
    path('profile/<int:user_id>/', profile_view),
]
