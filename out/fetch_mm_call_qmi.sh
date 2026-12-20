#!/bin/bash
cd /home/yao14/gauguin/mm-src
code=$(curl -sL --max-time 60 -o mm-call-qmi.c -w "%{http_code}" "https://sources.debian.org/data/main/m/modemmanager/1.24.2-2/src/mm-call-qmi.c")
echo "http=$code size=$(stat -c %s mm-call-qmi.c 2>/dev/null)"
echo "=== dial_call / start 相关 ==="
grep -n "dial_call\|DIAL_CALL\|set_" mm-call-qmi.c | head -40
echo CALL_QMI_FETCH_DONE
