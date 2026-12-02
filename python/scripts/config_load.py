from dotenv import load_dotenv
import os

class postgres_config:
    load_dotenv(r"/home/satish/GIT/de-90-roadmap/python/config/.env")
    hostname = os.getenv("hostname")
    username = os.getenv("username")
    password = os.getenv("password")
    port = int(os.getenv("port"))
    database = os.getenv("database")

