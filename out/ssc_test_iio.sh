#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== start iio-sensor-proxy ==="
systemctl restart iio-sensor-proxy 2>&1
sleep 3
systemctl status iio-sensor-proxy --no-pager -l 2>&1 | head -16
echo "=== journal ==="
journalctl -u iio-sensor-proxy --since "-2min" --no-pager | tail -20
echo "=== monitor-sensor help ==="
monitor-sensor --help 2>&1 | head -15
echo "=== monitor-sensor 测试（8s） ==="
timeout 8 monitor-sensor --accelerometer --light --orientation 2>&1 | head -30
echo "=== dbus 属性 ==="
busctl status net.hadess.SensorProxy 2>&1 | head -5
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer 2>&1
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy LightLevel 2>&1
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy AccelOrientation 2>&1
echo SSC_TEST_IIO_DONE
'
echo RC=$?
