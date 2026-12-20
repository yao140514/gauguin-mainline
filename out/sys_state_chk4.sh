#!/bin/sh
echo "=== phosh drop-in ==="; ls /etc/systemd/system/phosh.service.d/ 2>&1; cat /etc/systemd/system/phosh.service.d/* 2>&1
echo "=== iio-sensor-proxy ==="; systemctl status iio-sensor-proxy --no-pager 2>&1 | head -14
echo "=== hexagonrpcd units ==="; systemctl status hexagonrpcd-adsp-sensorspd hexagonrpcd-adsp-rootpd --no-pager 2>&1 | grep -E "●|Loaded|Active|Main PID|status" | head -12
echo "=== busctl HasAccel/HasLight ==="; busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer 2>&1; busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasLightSensor 2>&1
echo "=== journal iio-sensor-proxy ==="; journalctl -u iio-sensor-proxy -n 15 --no-pager 2>&1 | tail -15
echo "=== journal hexagonrpcd-sensorspd ==="; journalctl -u hexagonrpcd-adsp-sensorspd -n 15 --no-pager 2>&1 | tail -15
echo "=== remoteproc states ==="; for r in /sys/class/remoteproc/remoteproc*; do echo "$r: $(cat $r/state 2>/dev/null) fw=$(cat $r/firmware 2>/dev/null)"; done
echo "=== dmesg fastrpc/sensor ==="; dmesg | grep -iE "fastrpc|hexagon|ssc|sensor|adsprpc|sensor_pd" | tail -12
echo DONE4
