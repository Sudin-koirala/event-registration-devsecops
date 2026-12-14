from django.http import JsonResponse
from django.urls import path
from django.views.decorators.http import require_safe


@require_safe
def catalog(request):
    return JsonResponse({"events": [{"id": 1, "name": "Marketing Workshop"}]})


urlpatterns = [path("events/", catalog)]
