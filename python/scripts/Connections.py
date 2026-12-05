import psycopg2
from config_load import *
import mysql.connector

class Connection:
    def postgres_connection(self):
        postgres_cred = postgres_config()
        conn = psycopg2.connect(
            host = postgres_cred.hostname,
            database = postgres_cred.database,
            user = postgres_cred.username,
            password = postgres_cred.password,
            port = postgres_cred.port
        )
        return conn
    def mysql_connection(self):
        mysql_cred = mysql_config()
        conn = mysql.connector.connect(
            host = mysql_cred.hostname,
            database = mysql_cred.database,
            user = mysql_cred.username,
            password = mysql_cred.password,
            port = mysql_cred.port
        )
        return conn