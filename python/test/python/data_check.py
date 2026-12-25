from faker import Faker
from faker_ecommerce import EcommerceProvider
from pathlib import Path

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

print(Path(__file__).parent.parent)