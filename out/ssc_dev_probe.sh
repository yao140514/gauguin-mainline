#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== os ==="
cat /etc/os-release | head -3
echo "=== mounts vendor/persist/firmware ==="
mount | grep -iE "vendor|persist|firmware|firmware_mnt" | head -10
ls -d /vendor /persist /mnt/vendor/persist /firmware /firmware_mnt 2>/dev/null
echo "=== qcom firmware dirs ==="
ls /usr/share/qcom 2>/dev/null | head
ls /lib/firmware/qcom 2>/dev/null | head
find /lib/firmware /usr/lib/firmware /usr/share/qcom -maxdepth 4 -iname "*adsp*" 2>/dev/null | head -20
echo "=== blocks ==="
lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINT 2>/dev/null | head -40
echo "=== apt packages ==="
dpkg -l | grep -iE "iio-sensor|libssc|qmi|qrtr|protobuf|hexagon|rmtfs|pd-mapper" | awk "{print \$2, \$3}"
echo "=== apt search rpcd/hexagon ==="
apt-cache search "hexagon\|rpcd\|rmtfs\|pd-mapper\|qrtr" 2>/dev/null | head -20
echo "=== existing sensor-service / iio ==="
ls /sys/bus/iio/devices 2>/dev/null
systemctl status iio-sensor-proxy 2>&1 | head -8
echo "=== dmesg adsp/sensor pd ==="
dmesg | grep -iE "sensor|adsp.*(crash|stop)|fastrpc" | tail -10
echo "=== qrtr-lookup node5 ==="
qrtr-lookup 2>/dev/null | awk "\$4==5" | head -25
echo DEV_PROBE_DONE
' 2>&1
echo RC=$?
