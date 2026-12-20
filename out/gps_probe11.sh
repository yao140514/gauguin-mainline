#!/bin/sh
# 等稳定后再试 MM 启用 GPS
echo "=== wait for modem ready ==="
i=0
while [ $i -lt 60 ]; do
  if mmcli -m 0 >/dev/null 2>&1; then break; fi
  i=$((i+1)); sleep 1
done
echo "waited $i s"
sleep 8
echo "=== status ==="
mmcli -m 0 --location-status 2>&1
echo "=== enable gps-raw ==="
mmcli -m 0 --location-enable-gps-raw 2>&1
echo "=== enable gps-nmea ==="
mmcli -m 0 --location-enable-gps-nmea 2>&1
echo "=== status after ==="
mmcli -m 0 --location-status 2>&1
echo "=== monitor 20s ==="
timeout 20 mmcli -m 0 --location-monitor 2>&1
echo "=== journal ==="
journalctl -u ModemManager --no-pager -n 12 2>&1 | tail -13
echo "=== DONE ==="
