#!/bin/sh
systemctl stop ModemManager
sleep 2
for m in lost; do
  echo "===== FULL $m ====="
  timeout 90 python3 -u /tmp/gps_mm_full.py $m 2>&1 | head -30
  sleep 1
done
systemctl start ModemManager
sleep 1
systemctl is-active ModemManager
echo "=== DONE ==="
