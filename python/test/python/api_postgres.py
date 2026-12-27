import psycopg2

conn = psycopg2.connect(
    host = '192.168.1.195',
    port = 22,
    user = 'satish',
    dbname = 'roadmap_practice',
    password = 'A0KghJXTuqfPVkQ-D2sUJiZ4-ScdL42ZRgBDwlh5'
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
