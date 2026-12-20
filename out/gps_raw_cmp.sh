#!/bin/sh
systemctl stop ModemManager
sleep 2
echo "=== python raw debug ==="
G_MESSAGES_DEBUG=all timeout 25 python3 -u /tmp/gps_instant_test.py instant > /tmp/py_instant_debug.txt 2>&1
grep -nE "\[inst|sent message|data   =|message     =|flags       =|transaction|translated" /tmp/py_instant_debug.txt | head -60
echo "=== pick the Start sent message block ==="
awk '/message     = "Start"/{found=1} found{print; n++} n>3{exit}' /tmp/py_instant_debug.txt
grep -n -B8 'message     = "Start"' /tmp/py_instant_debug.txt | head -40
systemctl start ModemManager
sleep 1
systemctl is-active ModemManager
echo "=== DONE ==="
