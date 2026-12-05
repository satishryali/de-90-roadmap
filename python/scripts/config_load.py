from dotenv import load_dotenv
import configparser
from pathlib import Path
import os

config_dir = Path(__file__).parent.parent / 'config/.env'
load_dotenv(config_dir)

config = configparser.ConfigParser()
config_path = os.getenv('config_path')
print(config_path)
config.read(config_path)


class postgres_config:
    
    hostname = config['postgres']["hostname"]
    username = config['postgres']["username"]
    password = config['postgres']["password"]
    port = config.getint('postgres',"port")
    database = config['postgres']["database"]

class mysql_config:

    hostname = config['mysql']["hostname"]
    username = config['mysql']["username"]
    password = config['mysql']["password"]
    port = config.getint('mysql',"port")
    database = config['mysql']["database"] 

