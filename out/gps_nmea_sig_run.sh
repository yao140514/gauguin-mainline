#!/bin/sh
systemctl stop ModemManager
sleep 2
for m in before after; do
  echo "===== MODE $m ====="
  timeout 35 python3 -u /tmp/gps_nmea_sig.py $m 2>&1 | head -20
  sleep 1
done
systemctl start ModemManager
sleep 1
systemctl is-active ModemManager
echo "=== DONE ==="
