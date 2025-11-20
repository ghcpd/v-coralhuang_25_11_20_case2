from django.contrib import admin
from django.urls import path

from project.myapp import views

urlpatterns = [
    path("admin/", admin.site.urls),
    path("", views.index, name="index"),
    path("profile/<int:user_id>/", views.profile_detail, name="profile-detail"),
]
