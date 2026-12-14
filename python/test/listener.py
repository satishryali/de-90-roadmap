import socket

with socket.socker() as listener:
    listener.bind(("192.168.1.195",9000))
    listener.listen()
    print("Waiting for a connection on port 9000...")

    connection,address = listener.accept()
    with connection:
        print("Connected to: ", address)
