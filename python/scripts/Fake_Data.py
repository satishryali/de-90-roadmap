from faker import Faker
from faker_ecommerce import EcommerceProvider
from csv import DictWriter
from pathlib import Path
from path_loader import PathLoader
import os


class DataGenerator:
    faker = Faker()
    faker.add_provider(EcommerceProvider)
    data = []

    for i in range(10):
        res = {"first_name" : faker.first_name(),
        "last_name" : faker.last_name(),
        "product_name" : faker.product_name(),
        "product_category" : faker.product_category(),
        "product_description" : faker.product_description(),
        "phone_number" : faker.phone_number(),
        "price" : faker.price()
        }

        data.append(res)
class faker(DataGenerator):
    PathLoader()
    file_path = os.getenv("data_folder") 
    data_path = Path(file_path) / "products_data.csv"
    field_name = ["first_name","last_name","product_name","product_category","product_description","phone_number",
                  "price"]
    with open(data_path,'w') as file:
        writer = DictWriter(file, fieldnames = field_name)
        writer.writeheader()
        for i in DataGenerator.data:
            writer.writerow(i)