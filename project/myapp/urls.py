from django.urls import path
from project.myapp import views

urlpatterns = [
    path('', views.index, name='index'),
    path('profile/<int:user_id>/', views.profile_view, name='profile'),
]
