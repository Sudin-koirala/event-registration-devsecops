import os

SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]
DEBUG = False
ROOT_URLCONF = "event_demo.urls"
ALLOWED_HOSTS = ["localhost", "127.0.0.1", "testserver"]
