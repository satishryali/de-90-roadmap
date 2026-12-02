from Connections import Connection

class Connection_test():
    def postgres_connection_test(self):
        cur = None
        conn = None
        try:
            postgres_conn = Connection()
            conn = postgres_conn.postgres_connection()
            cur = conn.cursor()
            cur.execute("""Select * from "Sales".sales;""")
            data = cur.fetchall()
            for i in data:
                print(i)
            print("connection Successful")
        except Exception:
            raise
        finally:
            if cur is not None:
                cur.close()
                print("Cursor closed")
            if conn is not None:
                conn.close()
                print("Connection Closed")

obj = Connection_test()
obj.postgres_connection_test()