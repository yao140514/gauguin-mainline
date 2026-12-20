#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
set -e
U=/etc/systemd/system/hexagonrpcd-adsp-sensorspd.service
cp $U ${U}.bak-$(date +%H%M)
sed -i "s|^ExecStart=.*|ExecStart=/usr/local/bin/hexagonrpcd -f /dev/fastrpc-adsp -d adsp -s -O /var/lib/hexagonrpcd/overlay|" $U
grep ExecStart $U
systemctl daemon-reload
systemctl restart hexagonrpcd-adsp-rootpd.service
sleep 1
systemctl restart hexagonrpcd-adsp-sensorspd.service
sleep 6
echo "=== 状态 ==="
systemctl is-active hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd iio-sensor-proxy
echo "=== sensorspd 日志摘要 ==="
journalctl -u hexagonrpcd-adsp-sensorspd --since "-30s" --no-pager | sed "s/.*hexagonrpcd\[[0-9]*\]: //" | sort | uniq -c | sort -rn | head -12
echo "=== overlay 内容 ==="
find /var/lib/hexagonrpcd -maxdepth 6 | head -20
echo "=== crash ==="
dmesg | grep -cE "sensor_process.*crash"
echo "=== ssccli proximity ==="
timeout 20 ssccli --sensor proximity --timeout 6 2>&1 | grep -v "Qrtr-DEBUG" | head -8
echo "=== ssccli accelerometer 2s ==="
timeout 6 ssccli --sensor accelerometer --timeout 3 2>&1 | grep -v "Qrtr-DEBUG" | head -4
echo SSC_OVERLAY_TEST_DONE
'
echo RC=$?
