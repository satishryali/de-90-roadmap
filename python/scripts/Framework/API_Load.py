import json 
import requests

url = "https://jsonplaceholder.typicode.com/users"

response = requests.get(url)
data = response.json()

with open("users_backup.json","w") as file:
    json.dump(data,file,indent=4)

print(f"Successfully moved {len(data)} records!")