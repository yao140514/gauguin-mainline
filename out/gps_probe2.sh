#!/bin/sh
# GPS/GNSS 探测 2：QMI LOC 能力、ModemManager Location API、QRTR 服务
echo "=== qmicli version ==="
qmicli --version 2>&1
echo "=== qmicli loc help ==="
qmicli --help-all 2>&1 | grep -iE "loc|gnss|gps" | head -80
echo "=== qmicli service list ==="
qmicli --help-all 2>&1 | grep -E "^\s+--[a-z0-9]+" | awk '{print $1}' | sed 's/^--//; s/-.*//' | sort -u | tr '\n' ' '; echo
echo "=== qrtr-lookup ==="
timeout 8 qrtr-lookup 2>&1 | head -60
echo "=== qrtr sysfs ==="
ls -l /sys/bus/qrtr/devices 2>&1
ls -l /sys/class/qrtr 2>&1
ls -l /sys/bus/virtio? 2>&1 | head -3
echo "=== ipcrtr ==="
ls -l /dev/ipcrtr /proc/net/qrtr 2>&1
cat /proc/net/qrtr 2>&1 | head -20
echo "=== mmcli location ==="
mmcli -m 0 --location-status 2>&1
mmcli -m 0 --location-get 2>&1
echo "=== mmcli --help-location ==="
mmcli --help-location 2>&1 | head -40
echo "=== qmicli -d qrtr://0 --dms-get-operating-mode ==="
timeout 10 qmicli -d qrtr://0 -p --dms-get-operating-mode 2>&1 | head -10
echo "=== qmicli qrtr loc try: --loc-get-nmea-types / --loc-start ==="
timeout 10 qmicli -d qrtr://0 -p --loc-get-nmea-types 2>&1 | head -10
echo "=== DONE ==="
