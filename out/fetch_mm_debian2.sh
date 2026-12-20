#!/bin/bash
cd /home/yao14/gauguin/mm-src
code=$(curl -sL --max-time 60 -o mm-broadband-modem-qmi.c -w "%{http_code}" "https://sources.debian.org/data/main/m/modemmanager/1.24.2-2/src/mm-broadband-modem-qmi.c")
echo "http=$code size=$(stat -c %s mm-broadband-modem-qmi.c 2>/dev/null)"
echo "=== dial_call 相关 ==="
grep -n "dial_call\|DIAL_CALL" mm-broadband-modem-qmi.c | head -20
echo DEBIAN2_DONE
