#!/bin/sh
systemctl stop ModemManager
sleep 2
for m in instant set_instant delayed; do
  echo "===== MODE $m ====="
  timeout 40 python3 -u /tmp/gps_instant_test.py $m 2>&1 | grep -E "\[inst|Error|Traceback" | head -12
  sleep 1
done
systemctl start ModemManager
sleep 1
systemctl is-active ModemManager
echo "=== DONE ==="
