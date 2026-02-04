"""
URL configuration for project.
"""
from django.urls import path
from project.myapp import views

urlpatterns = [
    path('profile/<int:user_id>/', views.profile_view, name='profile'),
]
