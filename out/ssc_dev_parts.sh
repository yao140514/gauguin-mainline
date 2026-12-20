#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== partitions ==="
cat /proc/partitions | head -60
echo "=== blkid ==="
blkid 2>/dev/null | head -40
echo "=== firmware qcom ==="
ls /lib/firmware/qcom | head -40
ls -d /lib/firmware/qcom/*/ 2>/dev/null
find /lib/firmware/qcom -maxdepth 2 -name "*adsp*" 2>/dev/null | head -15
echo "=== vendor/persist存在? ==="
ls -la / | head -30
ls /usr/share/qcom* /usr/lib/qcom* /vendor* /persist* 2>/dev/null | head -20
echo "=== rmtfs/pd-mapper 服务 ==="
systemctl list-units --type=service --all 2>/dev/null | grep -iE "rmtfs|pd-mapper|qmi|qrtr|hexagon|sensor|iio" | head -15
echo PARTS_DONE
' 2>&1
echo RC=$?
