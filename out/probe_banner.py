#!/usr/bin/env python3
"""探测设备 USB 网络上的 telnet/ssh 服务 banner"""
import socket

HOSTS = ["192.168.137.2"]
PORTS = [22, 23, 2323]

for h in HOSTS:
    for p in PORTS:
        s = socket.socket()
        s.settimeout(4)
        try:
            s.connect((h, p))
        except Exception as e:
            print("%s:%d connect fail %s" % (h, p, e))
            s.close()
            continue
        try:
            s.settimeout(3)
            data = s.recv(200)
            print("%s:%d banner=%r" % (h, p, data[:120]))
        except socket.timeout:
            print("%s:%d connected, no banner (timeout)" % (h, p))
        except Exception as e:
            print("%s:%d recv err %s" % (h, p, e))
        s.close()
