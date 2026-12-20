#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
set -e
R=/usr/lib/udev/rules.d/80-iio-sensor-proxy.rules
cp $R ${R}.bak-$(date +%H%M)
sed -i "s/\"ssc-light ssc-compass\"/\"ssc-light ssc-compass ssc-accel ssc-proximity\"/g" $R
grep -n "fastrpc" $R
udevadm control --reload-rules
udevadm trigger --action=change /sys/class/misc/fastrpc-adsp
sleep 1
udevadm info /dev/fastrpc-adsp | grep IIO
systemctl restart iio-sensor-proxy
sleep 3
echo "=== is-active ==="
systemctl is-active iio-sensor-proxy
echo "=== journal ==="
journalctl -u iio-sensor-proxy --since "-1min" --no-pager | tail -10
echo "=== monitor-sensor 8s ==="
timeout 8 monitor-sensor --accel --light --compass --proximity 2>&1 | head -25
echo "=== busctl ==="
for p in HasAccelerometer HasLightSensor HasCompass HasProximity LightLevel AccelOrientation CompassHeading ProximityNear; do
  echo -n "$p = "; busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy $p 2>&1 | head -1
done
echo SSC_FIX_UDEV_DONE
'
echo RC=$?
