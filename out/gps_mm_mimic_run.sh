#!/bin/sh
systemctl stop ModemManager
sleep 2
for m in lost consumed; do
  echo "===== MIMIC $m ====="
  timeout 45 python3 -u /tmp/gps_mm_mimic.py $m 2>&1 | grep -E "\[mimic|Error|Traceback" | head -15
  sleep 1
done
systemctl start ModemManager
sleep 1
systemctl is-active ModemManager
echo "=== DONE ==="
