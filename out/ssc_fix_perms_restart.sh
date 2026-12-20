#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
BASE=/usr/share/qcom/sm7225/Xiaomi/gauguin
chown -R root:root /usr/share/qcom
chmod -R a+rX $BASE
ls -la $BASE $BASE/sensors | head -20
echo "=== 重启服务 ==="
systemctl restart hexagonrpcd-adsp-rootpd.service
sleep 1
systemctl restart hexagonrpcd-adsp-sensorspd.service
sleep 3
echo "=== rootpd 日志 ==="
journalctl -u hexagonrpcd-adsp-rootpd --no-pager -n 15 | tail -15
echo "=== sensorspd 日志（去重计数） ==="
journalctl -u hexagonrpcd-adsp-sensorspd --no-pager -n 200 | tail -40
echo "=== 等待 50s 后 dmesg ==="
sleep 50
dmesg | tail -5
echo "sensor_process crash 总数: $(dmesg | grep -cE "sensor_process.*crash")"
echo "=== qrtr node5 ==="
qrtr-lookup 2>/dev/null | awk "\$4==5" | head -25
echo SSC_FIX_DONE
'
echo RC=$?
