import requests
from fastapi import FastAPI,HTTPException,Body

app = FastAPI()

@app.get("/customers/{customer_id}")
def get_customer(customer_id:int):
    import psycopg2

    conn = psycopg2.connect(
        host = '192.168.1.195',
        port = 15432,
        user = 'roadmap_practice',
        dbname = 'roadmap_practice',
    )
    cur = conn.cursor()

    cur.execute("select * from roadmap_practice.public.customers where id = %s",(customer_id,))

    print("Connection successfull")

    data = cur.fetchall()
    if not data:
        raise HTTPException(status_code = 404,detail = "Customer not found")
    for i in data:
        return i
    cur.close()
    conn.close()
    print("Connection closed")

@app.patch("/customers/{customer_id}")
def update_customer(customer_id:int,status:str = Body(embed=True)):
    import psycopg2

    conn = psycopg2.connect(
        host = '192.168.1.195',
        port = 15432,
        user = 'roadmap_practice',
        dbname = 'roadmap_practice',
    )
    cur = conn.cursor()

    cur.execute("update roadmap_practice.public.customers set status = %s where id = %s RETURNING id, status;",(status, customer_id))
    conn.commit()
    print("Connection successfull")

    data = cur.fetchall()

    if not data:
        raise HTTPException(status_code = 404,detail = "Customer not found")

    for i in data:
        return i

    cur.close()
    conn.close()
    print("Connection closed")
