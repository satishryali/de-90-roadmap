from fastapi import FastAPI
from api import app

app = FastAPI()

@app.get("/customers")
def get_customers():
    return {"message" : "Customer API is working"}
