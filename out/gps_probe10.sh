#!/bin/sh
# 等 ModemManager 的 modem0 就绪后启用 GPS
i=0
while [ $i -lt 40 ]; do
  if mmcli -m 0 >/dev/null 2>&1; then break; fi
  i=$((i+1)); sleep 1
done
echo "waited $i s; mmcli -L:"
mmcli -L 2>&1
echo "=== status before ==="
mmcli -m 0 --location-status 2>&1
echo "=== enable gps-nmea ==="
mmcli -m 0 --location-enable-gps-nmea 2>&1
echo "=== enable gps-raw ==="
mmcli -m 0 --location-enable-gps-raw 2>&1
echo "=== status after ==="
mmcli -m 0 --location-status 2>&1
echo "=== monitor 25s ==="
timeout 25 mmcli -m 0 --location-monitor 2>&1
echo "=== get ==="
mmcli -m 0 --location-get 2>&1
echo "=== MM journal tail ==="
journalctl -u ModemManager --no-pager -n 20 2>&1 | tail -21
echo "=== DONE ==="
