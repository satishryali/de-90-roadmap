import psycopg2
from config_load import *

class Connection:
    def postgres_connection(self):
        cred = postgres_config()
        conn = psycopg2.connect(
            host = cred.hostname,
            database = cred.database,
            user = cred.username,
            password = cred.password,
            port = cred.port
        )
        return conn
