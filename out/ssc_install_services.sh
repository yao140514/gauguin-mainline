#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
set -e
getent group fastrpc >/dev/null || groupadd -r fastrpc
id fastrpc >/dev/null 2>&1 || useradd -r -g fastrpc -d /var/lib/fastrpc -s /usr/sbin/nologin fastrpc
mkdir -p /var/lib/fastrpc && chown fastrpc:fastrpc /var/lib/fastrpc

cat > /etc/udev/rules.d/10-fastrpc.rules <<EOF
SUBSYSTEM=="misc", KERNEL=="fastrpc-*", OWNER="fastrpc", GROUP="fastrpc", MODE="600"
EOF
udevadm control --reload-rules 2>/dev/null || true
chown fastrpc:fastrpc /dev/fastrpc-adsp && chmod 600 /dev/fastrpc-adsp

cat > /etc/systemd/system/hexagonrpcd-adsp-rootpd.service <<EOF
[Unit]
Description=Server for FastRPC remote procedure calls from Qualcomm ADSP - RootPD
Conflicts=suspend.target
Before=suspend.target
ConditionPathExists=!/dev/fastrpc-sdsp
ConditionPathExists=/dev/fastrpc-adsp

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
ConditionPathExists=/dev/fastrpc-adsp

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
systemctl enable hexagonrpcd-adsp-rootpd.service hexagonrpcd-adsp-sensorspd.service
systemctl restart hexagonrpcd-adsp-rootpd.service
sleep 2
systemctl restart hexagonrpcd-adsp-sensorspd.service
sleep 4
echo "=== status rootpd ==="
systemctl status hexagonrpcd-adsp-rootpd.service --no-pager -l | head -20
echo "=== status sensorspd ==="
systemctl status hexagonrpcd-adsp-sensorspd.service --no-pager -l | head -20
echo "=== journal ==="
journalctl -u hexagonrpcd-adsp-rootpd -u hexagonrpcd-adsp-sensorspd --no-pager -n 30 | tail -30
echo "=== dmesg sensor ==="
dmesg | grep -iE "sensor_process|fastrpc" | tail -8
echo SSC_SERVICES_DONE
'
echo RC=$?
