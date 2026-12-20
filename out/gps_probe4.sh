#!/bin/sh
# GPS 探测 4：gps-nmea 单独启用、分区、ModemManager 日志、persist
echo "=== only enable gps-nmea ==="
mmcli -m 0 --location-enable-gps-nmea 2>&1
sleep 2
mmcli -m 0 --location-status 2>&1
echo "=== disable all gps then try raw only ==="
mmcli -m 0 --location-disable-gps-nmea --location-disable-gps-raw 2>&1
mmcli -m 0 --location-enable-gps-raw 2>&1
echo "=== partitions ==="
ls -l /dev/disk/by-partlabel/ 2>&1 | head -60
echo "=== mount ==="
mount | grep -iE "persist|modem|firmware|efs" 
cat /proc/mounts | grep -iE "persist|modem|efs"
echo "=== /lib/firmware/qcom ==="
ls -l /lib/firmware/qcom/ 2>&1 | head -40
ls -l /lib/firmware/qcom/gauguin 2>&1 | head -40
echo "=== modem-start service ==="
cat /etc/systemd/system/modem-start.service 2>/dev/null || systemctl cat modem-start.service 2>&1
echo "=== MM journal last 40 ==="
journalctl -u ModemManager --no-pager -n 40 2>&1 | tail -45
echo "=== MM conf ==="
cat /etc/ModemManager/ModemManager.conf 2>/dev/null | grep -vE "^\s*#|^\s*$" | head -30
ls /etc/ModemManager/ModemManager.conf.d/ /etc/ModemManager/conf.d/ 2>&1
echo "=== rmtfs service ==="
systemctl cat rmtfs.service 2>&1 | head -30
echo "=== DONE ==="
