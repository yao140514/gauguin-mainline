#!/bin/sh
echo "=== sensorspd journal (boot, head 25) ==="; journalctl -u hexagonrpcd-adsp-sensorspd -b --no-pager 2>/dev/null | head -25
echo "=== ssccli test ==="; which ssccli; timeout 10 ssccli --sensor accelerometer 2>&1 | head -5
echo "=== restart iio-sensor-proxy ==="; systemctl restart iio-sensor-proxy; sleep 6
systemctl status iio-sensor-proxy --no-pager 2>&1 | grep -E "Active|Main PID"
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer 2>&1
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy AccelerometerOrientation 2>&1
echo "=== journal iio after restart ==="; journalctl -u iio-sensor-proxy -n 10 --no-pager 2>&1 | tail -10
echo FIX1_DONE
