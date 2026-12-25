from Connections import Connection

class Connection_test(Connection):
    def conn_test(self,db_type):
        cur = None
        conn = None
        if db_type == 'postgres':
            try:
                conn = self.postgres_connection()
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
        elif db_type == 'mysql':
            try:
                conn = self.mysql_connection()
                cur = conn.cursor()
                cur.execute("select 1 from DUAL;")
                data = cur.fetchone()
                print(data)
            except Exception:
                raise
            finally:
                if cur is not None:
                    cur.close()
                    print("mysql cursor closed")
                if conn is not None:
                    conn.close()
                    print("mysql connection closed")

obj = Connection_test()
obj.conn_test("mysql")
