#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
cat > /etc/udev/rules.d/99-gauguin-sensors.rules <<EOF
# gauguin ICM4x6xx accelerometer: vendor orient x=-x, y=-y, z=+z
SUBSYSTEM=="misc", KERNEL=="fastrpc-adsp*", ENV{ACCEL_MOUNT_MATRIX}="-1, 0, 0; 0, -1, 0; 0, 0, 1"
EOF
udevadm control --reload-rules
udevadm trigger --action=change /sys/class/misc/fastrpc-adsp
sleep 1
echo "=== udev 属性 ==="
udevadm info /dev/fastrpc-adsp | grep -E "ACCEL_MOUNT_MATRIX|IIO_SENSOR_PROXY_TYPE"
echo "=== 重启 iio-sensor-proxy ==="
systemctl restart iio-sensor-proxy
sleep 2
systemctl is-active iio-sensor-proxy
journalctl -u iio-sensor-proxy --since "-1min" --no-pager | tail -5
echo "=== monitor-sensor 5s ==="
timeout 5 monitor-sensor --accel 2>&1 | head -12
echo SENSOR_FIX_MOUNT_MATRIX_DONE
'
echo RC=$?
