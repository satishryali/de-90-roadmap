from Connections import Connection
import Fake_Data as Fake_Data
from csv import reader
from pathlib import Path
import os
from path_loader import PathLoader



class Postgres_load:
    def csv_load(self):
        conn = Connection.postgres_connection(self)
        cur = conn.cursor()
        PathLoader()
        file_path = os.getenv("data_folder")
        data_path = Path(file_path) / "products_data.csv"
        with open(data_path,'r') as file:
            read = reader(file)
            sql_query = """INSERT INTO "Sales".products(first_name,last_name,
            product_name,product_category,
            product_description,phone_number,price) values
            (%s,%s,%s,%s,%s,%s,%s)"""
            for i in read:
                cur.execute(sql_query,i)
                conn.commit()

obj = Postgres_load()
obj.csv_load()