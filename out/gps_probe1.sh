#!/bin/sh
# GPS/GNSS 只读探测脚本（设备端）
echo "=== uname ==="
uname -a
echo "=== gnss class/dev ==="
ls -l /sys/class/gnss 2>&1
ls -l /dev/gnss* 2>&1
ls -l /sys/bus/platform/devices 2>/dev/null | grep -iE "gnss|loc|modem" 
echo "=== qrtr ==="
ls -l /dev/qrtr* /dev/qrtr-tun 2>&1
lsmod 2>/dev/null | grep -iE "qrtr|qmi|gnss|rmnet|wwan" 
cat /proc/modules 2>/dev/null | grep -iE "qrtr|qmi|gnss|rmnet|wwan"
echo "=== /dev ==="
ls -l /dev/ | grep -iE "qmi|wwan|rmnet|mhi|ipc|loc|gps|socp|gnss|smd|rpmsg"
echo "=== wwan ==="
ls -l /sys/class/wwan 2>&1
ls -l /sys/class/wwan/*/ 2>&1
echo "=== net ==="
ip link 2>/dev/null | grep -iE "wwan|rmnet|mhi" 
echo "=== proc net ==="
ls /sys/class/net/
echo "=== dmesg gnss/loc/qrtr ==="
dmesg | grep -iE "gnss|qrtr|loc_|qmi|wwan|mhi" | tail -40
echo "=== device tree gnss/loc nodes ==="
find /proc/device-tree -iname "*gnss*" -o -iname "*loc*" 2>/dev/null | head -30
for f in $(find /proc/device-tree -maxdepth 3 -iname "*gnss*" 2>/dev/null); do echo "--- $f"; xxd "$f" 2>/dev/null | head -5; done
echo "=== remoteproc ==="
cat /sys/class/remoteproc/remoteproc0/name /sys/class/remoteproc/remoteproc0/state 2>&1
cat /sys/class/remoteproc/remoteproc1/name /sys/class/remoteproc/remoteproc1/state 2>&1
echo "=== rpmsg ==="
ls /sys/bus/rpmsg/devices/ 2>&1
echo "=== moderation/modem ==="
mmcli -L 2>&1
mmcli -m any 2>&1 | head -40
echo "=== tools ==="
for t in qmicli gpsd gpsctl mmcli qrtr-lookup qrtr icmp6test socat python3; do command -v $t 2>&1; done
echo "=== systemd services ==="
systemctl list-units --type=service --no-pager 2>/dev/null | grep -iE "gps|gnss|loc|modem|qrtr|qmi" 
echo "=== packages ==="
dpkg -l 2>/dev/null | grep -iE "gpsd|libqmi|qmi|modemmanager|libqrtr|gnss" | head -20
echo "=== kernel config ==="
if [ -r /proc/config.gz ]; then zcat /proc/config.gz | grep -iE "GNSS|QMI|QRTR|WWAN|MHI|RMNET|LOC"; else echo "no /proc/config.gz"; fi
echo "=== socinfo ==="
cat /sys/devices/soc0/soc_id /sys/devices/soc0/machine 2>&1
echo "=== location files ==="
ls -l /vendor /system/vendor /data/vendor 2>&1 | head -10
echo "=== DONE ==="
