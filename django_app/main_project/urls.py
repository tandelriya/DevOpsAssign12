from django.contrib import admin
from django.urls import path
from django.http import HttpResponse

def index(request):
    return HttpResponse('<h1>DevOps Assignment - Django App</h1><p>It works with PostgreSQL!</p>')

urlpatterns = [
    path('admin/', admin.site.urls),
    path('', index),
]
