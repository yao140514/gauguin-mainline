#!/bin/sh
# 停 MM 运行 python LOC 客户端，然后恢复 MM
echo "=== stop MM ==="
systemctl stop ModemManager
sleep 2
echo "=== run gps_loc_test.py ==="
python3 -u /tmp/gps_loc_test.py
echo "=== start MM ==="
systemctl start ModemManager
sleep 1
systemctl is-active ModemManager
echo "=== DONE ==="
