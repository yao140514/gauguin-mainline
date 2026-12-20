#!/bin/sh
# GPS 探测 3：通过 ModemManager 启用 GPS 并读取位置/NMEA
echo "=== enable gps-raw + gps-nmea ==="
mmcli -m 0 --location-enable-gps-raw --location-enable-gps-nmea 2>&1
sleep 1
echo "=== status after enable ==="
mmcli -m 0 --location-status 2>&1
echo "=== get immediately ==="
mmcli -m 0 --location-get 2>&1
echo "=== monitor 45s ==="
timeout 45 mmcli -m 0 --location-monitor 2>&1
echo "=== get after monitor ==="
mmcli -m 0 --location-get 2>&1
echo "=== status ==="
mmcli -m 0 --location-status 2>&1
echo "=== dmesg recent ==="
dmesg | tail -15
echo "=== DONE ==="
