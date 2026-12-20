#!/bin/sh
echo "=== disable 3gpp location ==="
mmcli -m 0 --location-disable-3gpp 2>&1
sleep 1
mmcli -m 0 --location-status 2>&1 | head -8
echo "=== enable gps-nmea ==="
mmcli -m 0 --location-enable-gps-nmea 2>&1
echo "=== status ==="
mmcli -m 0 --location-status 2>&1 | head -8
echo "=== DONE ==="
