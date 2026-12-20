#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
set -e
TS=$(date +%H%M)
cp /etc/systemd/system/hexagonrpcd-adsp-rootpd.service /etc/systemd/system/hexagonrpcd-adsp-rootpd.service.bak-$TS
cp /etc/systemd/system/hexagonrpcd-adsp-sensorspd.service /etc/systemd/system/hexagonrpcd-adsp-sensorspd.service.bak-$TS
cat > /etc/systemd/system/hexagonrpcd-adsp-rootpd.service <<EOF
[Unit]
Description=Server for FastRPC remote procedure calls from Qualcomm ADSP - RootPD
Conflicts=suspend.target
Before=suspend.target
ConditionPathExists=!/dev/fastrpc-sdsp

[Service]
ExecStart=/usr/local/bin/hexagonrpcd -f /dev/fastrpc-adsp -d adsp
Restart=always
RestartSec=3
User=fastrpc
Group=fastrpc

[Install]
WantedBy=multi-user.target
EOF
cat > /etc/systemd/system/hexagonrpcd-adsp-sensorspd.service <<EOF
[Unit]
Description=Server for FastRPC remote procedure calls from Qualcomm ADSP - sensorspd
Conflicts=suspend.target
Before=suspend.target
After=hexagonrpcd-adsp-rootpd.service
ConditionPathExists=!/dev/fastrpc-sdsp

[Service]
ExecStart=/usr/local/bin/hexagonrpcd -f /dev/fastrpc-adsp -d adsp -s
Restart=always
RestartSec=3
User=fastrpc
Group=fastrpc

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
echo "=== registry 权限 ==="
ls -la /usr/share/qcom/sm7225/Xiaomi/gauguin/sensors/
systemctl start hexagonrpcd-adsp-rootpd.service
sleep 1
systemctl start hexagonrpcd-adsp-sensorspd.service
sleep 5
systemctl is-active hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd
echo "=== sensorspd 日志 ==="
journalctl -u hexagonrpcd-adsp-sensorspd --since "-30s" --no-pager | tail -15
echo "=== 等 50s ==="
sleep 50
echo "crash 总数: $(dmesg | grep -cE "sensor_process.*crash")"
dmesg | grep -E "sensor_process.*crash|USER-PD|SNS_REG" | tail -4
uptime
echo FIX_UNITS_DONE
'
echo RC=$?
