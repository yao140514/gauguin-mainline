#!/bin/sh
# LOC session id 16 测试
echo "=== stop MM ==="
systemctl stop ModemManager
sleep 2
for c in "nmea sid16" "nmea sid16 mm" "nmea default"; do
  echo "===== CASE: $c ====="
  timeout 40 python3 -u /tmp/gps_loc_case.py $c 2>&1 | grep -E "\[case .*(OK|ERR|calling|timeout)|Traceback" | head -12
  sleep 1
done
echo "=== start MM ==="
systemctl start ModemManager
sleep 1
systemctl is-active ModemManager
echo "=== DONE ==="
