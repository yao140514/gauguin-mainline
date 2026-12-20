#!/usr/bin/env python3
# 绑定移动数据接口 qmapmux0.0 测试 TCP/HTTP 连通性
import socket

DEV = b"qmapmux0.0"

# 1) TCP connect 到 223.5.5.5:53（握手成功即网络通）
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_BINDTODEVICE, DEV)
s.settimeout(8)
try:
    s.connect(("223.5.5.5", 53))
    print("TCP via qmapmux0.0: CONNECTED 223.5.5.5:53")
except Exception as e:
    print("TCP via qmapmux0.0 ERROR:", e)
finally:
    s.close()

# 2) UDP DNS 查询 via 223.5.5.5
u = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
u.setsockopt(socket.SOL_SOCKET, socket.SO_BINDTODEVICE, DEV)
u.settimeout(8)
try:
    q = b"\x12\x34\x01\x00\x00\x01\x00\x00\x00\x00\x00\x00\x07example\x03com\x00\x00\x01\x00\x01"
    u.sendto(q, ("223.5.5.5", 53))
    r, a = u.recvfrom(512)
    print("UDP DNS via qmapmux0.0: GOT", len(r), "bytes from", a)
except Exception as e:
    print("UDP DNS via qmapmux0.0 ERROR:", e)
finally:
    u.close()
print("MOBILE_TEST_DONE")
