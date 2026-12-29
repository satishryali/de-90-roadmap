import psycopg2

conn = psycopg2.connect(
    host = '192.168.1.195',
    port = 15432,
    user = 'roadmap_practice',
    dbname = 'roadmap_practice',
)

cur = conn.cursor()

cur.execute("select * from roadmap_practice.public.customers;")

print("Connection successfull")

data = cur.fetchall()
for i in data:
    print(i)

cur.close()
conn.close()
print("Connection closed")
