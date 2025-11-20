from django.urls import path, include
from django.http import HttpResponse

urlpatterns = [
    path('', lambda request: HttpResponse('OK')),
    path('profile/', include('project.myapp.urls')),
]
