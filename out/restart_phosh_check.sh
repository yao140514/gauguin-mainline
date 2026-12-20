#!/bin/bash
ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56 '
echo "=== drop-ins ==="
cat /etc/systemd/system/phosh.service.d/wait-iio.conf
cat /etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf
ls -la /usr/local/bin/wait-iio-accel
echo "=== restart phosh ==="
systemctl restart phosh
sleep 8
systemctl is-active phosh iio-sensor-proxy
echo "=== phosh journal since restart ==="
journalctl -b -u phosh --since "-1min" --no-pager | tail -20
echo "=== wait-iio output ==="
journalctl -b -u phosh --no-pager | grep -i "wait-iio" | tail -5
echo "=== sensor props ==="
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer AccelerometerOrientation AccelerometerTilt 2>&1
echo "=== nm again ==="
nmcli general status | head -3
nmcli -f DEVICE,TYPE,STATE,CONNECTION device status | grep -E "qrtr0|qmapmux|wlan0"
echo PHOSH_RESTART_DONE
'
echo RC=$?
