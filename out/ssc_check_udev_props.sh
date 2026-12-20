#!/bin/bash
echo "=== 3.9 udev 规则 ==="
cat /home/yao14/gauguin/dl/iio-sensor-proxy-3.9/data/80-iio-sensor-proxy.rules
echo "=== 设备上的 rules & udev 属性 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
cat /usr/lib/udev/rules.d/80-iio-sensor-proxy.rules
echo "--- udevadm info /dev/fastrpc-adsp ---"
udevadm info /dev/fastrpc-adsp 2>&1 | grep -iE "IIO|DEVNAME|SUBSYSTEM" | head
echo "--- 触发 udev ---"
udevadm control --reload-rules
udevadm trigger --action=change /sys/class/misc/fastrpc-adsp 2>&1 || udevadm trigger --subsystem-match=misc 2>&1
sleep 1
udevadm info /dev/fastrpc-adsp 2>&1 | grep -iE "IIO" | head
echo "--- 现在启动 iio-sensor-proxy ---"
systemctl start iio-sensor-proxy
sleep 3
systemctl is-active iio-sensor-proxy
journalctl -u iio-sensor-proxy --since "-1min" --no-pager | tail -6
'
echo CHECK_UDEV_PROPS_DONE
