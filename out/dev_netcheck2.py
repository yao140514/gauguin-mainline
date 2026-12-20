#!/usr/bin/env python3
import urllib.request, socket
socket.setdefaulttimeout(12)
for u in ['http://ports.ubuntu.com/ubuntu-ports/pool/main/m/modemmanager/',
          'https://gitlab.freedesktop.org/',
          'https://sources.debian.org/']:
    try:
        r = urllib.request.urlopen(u)
        data = r.read(400)
        print(u, '->', r.status, len(data))
    except Exception as e:
        print(u, 'ERR', repr(e)[:160])
