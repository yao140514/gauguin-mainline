#!/bin/sh
# 启用 ModemManager debug 日志后重试 GPS，抓 QMI LOC 细节
mkdir -p /etc/systemd/system/ModemManager.service.d
cat > /etc/systemd/system/ModemManager.service.d/debug.conf <<'EOF'
[Service]
ExecStart=
ExecStart=/usr/sbin/ModemManager --debug
EOF
systemctl daemon-reload
systemctl restart ModemManager
echo "=== wait modem ==="
i=0
while [ $i -lt 90 ]; do
  if mmcli -m 0 >/dev/null 2>&1; then break; fi
  i=$((i+1)); sleep 1
done
echo "waited $i s"
sleep 12
echo "=== enable gps-nmea ==="
mmcli -m 0 --location-enable-gps-nmea 2>&1
echo "=== status ==="
mmcli -m 0 --location-status 2>&1
echo "=== journal LOC lines ==="
journalctl -u ModemManager --no-pager --since "-2 minutes" 2>/dev/null | grep -iE "loc|nmea|gps|indication" | tail -60
echo "=== DONE ==="
