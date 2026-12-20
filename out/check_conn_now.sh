#!/bin/bash
ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56 '
echo "=== date ==="; date
echo "=== nmcli general ==="
nmcli general status
echo "=== connectivity ==="
nmcli networking connectivity
echo "=== devices ==="
nmcli device status
echo "=== active cons ==="
nmcli -f NAME,UUID,TYPE,DEVICE,STATE connection show --active
echo "=== qrtr0 detail ==="
nmcli -f GENERAL.STATE,GENERAL.CONNECTION,IP4.ADDRESS,IP6.ADDRESS device show qrtr0 2>&1 | head -20
echo "=== qmapmux addr/route ==="
ip -br addr show qmapmux0.0 2>&1
ip route | head -20
echo "=== modem ==="
mmcli -L 2>&1
mmcli -m 0 2>&1 | grep -E "state|power|signal|registration|operator|failed|reason" | head -20
echo "=== phosh ==="
systemctl is-active phosh iio-sensor-proxy hexagonrpcd-adsp-sensorspd 2>&1
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer AccelerometerOrientation 2>&1
echo "=== phosh journal tail ==="
journalctl -b -u phosh --no-pager 2>&1 | tail -15
echo "=== ConnectivityCheck ==="
grep -rn "connectivity\|uri" /etc/NetworkManager/NetworkManager.conf /etc/NetworkManager/conf.d/ 2>/dev/null | head -20
cat /usr/lib/NetworkManager/conf.d/20-connectivity-ubuntu.conf 2>/dev/null
echo CHECK_DONE
'
echo RC=$?
