import requests
from fastapi import FastAPI

app = FastAPI()

@app.get("/customers/{customer_id}")
def get_customer(customer_id:int):
    import psycopg2

    conn = psycopg2.connect(
        host = '192.168.1.195',
        port = 15432,
        user = 'roadmap_practice',
        dbname = 'roadmap_practice',
        password = 'A0KghJXTuqfPVkQ-D2sUJiZ4-ScdL42ZRgBDwlh5'
    )
    cur = conn.cursor()

    cur.execute("select * from roadmap_practice.public.customers where id = %s",(customer_id,))

    print("Connection successfull")

    data = cur.fetchall()
    for i in data:
        return i

    cur.close()
    conn.close()
    print("Connection closed")
