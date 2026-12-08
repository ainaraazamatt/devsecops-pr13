import os

DB_HOST = os.getenv("DB_HOST", "db.internal.local")
DB_USER = os.getenv("DB_USER", "portal")
DB_PASSWORD = os.getenv("DB_PASSWORD")
API_TOKEN = os.getenv("API_TOKEN")
DEBUG = False
