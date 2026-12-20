echo "=== rule"
cat /etc/udev/rules.d/99-gauguin-sensors.rules 2>&1
echo "=== udev info"
udevadm info /dev/fastrpc-adsp 2>&1 | grep -iE 'IIO|ACCEL|MOUNT'
echo "=== iio service"
systemctl status iio-sensor-proxy --no-pager -l 2>&1 | head -12
echo "=== ssc accel"
timeout 5 ssccli --sensor accelerometer 2>&1 | tail -2
echo "=== ssc light"
timeout 5 ssccli --sensor light 2>&1 | tail -1
echo "=== monitor-sensor"
timeout 5 monitor-sensor --accel 2>&1 | head -10
echo "=== busctl props"
for p in HasAccelerometer AccelOrientation; do echo -n "$p="; busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy $p 2>&1 | head -1; done
echo "=== phosh ver"
dpkg -l | grep -E 'phosh|phoc|iio-sensor' | awk '{print $2,$3}' | head -6
