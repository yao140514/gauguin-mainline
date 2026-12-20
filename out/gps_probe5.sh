#!/bin/sh
# GPS 探测 5：停 MM，用 qmicli 直连 QMI LOC
echo "=== partitions (persist/modemst/fsg/fsc/misc) ==="
ls -l /dev/disk/by-partlabel/ | grep -iE "persist|modemst|fsg|fsc|misc|efs|modem"
echo "=== stop ModemManager ==="
systemctl stop ModemManager
sleep 3
systemctl is-active ModemManager
echo "=== loc get-operation-mode ==="
timeout 10 qmicli -d qrtr://0 --loc-get-operation-mode 2>&1
echo "=== loc get-nmea-types ==="
timeout 10 qmicli -d qrtr://0 --loc-get-nmea-types 2>&1
echo "=== loc get-engine-lock ==="
timeout 10 qmicli -d qrtr://0 --loc-get-engine-lock 2>&1
echo "=== loc start standalone + report ==="
timeout 70 qmicli -d qrtr://0 -p --loc-set-nmea-types=gga,gsa,gsv,rmc,vtg --loc-set-operation-mode=standalone --loc-start --loc-timeout=50 --loc-get-position-report --loc-get-gnss-sv-info 2>&1
echo "=== loc stop ==="
timeout 15 qmicli -d qrtr://0 --loc-stop 2>&1
echo "=== start ModemManager ==="
systemctl start ModemManager
sleep 1
systemctl is-active ModemManager
echo "=== DONE ==="
