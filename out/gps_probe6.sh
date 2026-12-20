#!/bin/sh
# GPS 探测 6：分步 qmicli + python GI 检查
echo "=== fstab ==="
cat /etc/fstab 2>&1
echo "=== stop MM ==="
systemctl stop ModemManager
sleep 2
echo "=== set nmea types ==="
timeout 15 qmicli -d qrtr://0 --loc-set-nmea-types=gga,gsa,gsv,rmc,vtg 2>&1
echo "=== start ==="
timeout 20 qmicli -d qrtr://0 --loc-start 2>&1
echo "=== get position report (timeout 45) ==="
timeout 60 qmicli -d qrtr://0 --loc-timeout=45 --loc-get-position-report 2>&1
echo "=== get sv info ==="
timeout 30 qmicli -d qrtr://0 --loc-timeout=15 --loc-get-gnss-sv-info 2>&1
echo "=== stop ==="
timeout 15 qmicli -d qrtr://0 --loc-stop 2>&1
echo "=== start MM ==="
systemctl start ModemManager
sleep 1
systemctl is-active ModemManager
echo "=== python gi / qmi typelib ==="
python3 -c "import gi; gi.require_version('Qmi','1.0'); from gi.repository import Qmi; print('Qmi GI OK', [x for x in dir(Qmi) if 'Client' in x or 'Device' in x or 'Loc' in x][:40])" 2>&1
echo "=== python gi install check ==="
dpkg -l | grep -E "python3-gi|gir1.2-qmi|gir1.2-qrtr" | awk '{print $2, $3}'
ls /usr/lib/aarch64-linux-gnu/girepository-1.0/ 2>/dev/null | grep -iE "qmi|qrtr"
echo "=== DONE ==="
