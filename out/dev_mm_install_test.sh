#!/bin/sh
# 安装补丁版 MM 到 /opt/mm-patched 并切换 systemd ExecStart，重启并检查
set -e
echo "=== ninja install ==="
ninja -C /tmp/mm-build install > /tmp/mm_install.log 2>&1 || { tail -20 /tmp/mm_install.log; exit 1; }
tail -3 /tmp/mm_install.log
echo "=== installed files ==="
ls -l /opt/mm-patched/sbin/ /opt/mm-patched/bin/ 2>&1 | head -10
ls /opt/mm-patched/lib/aarch64-linux-gnu/ | head -10
echo "=== write systemd drop-in ==="
mkdir -p /etc/systemd/system/ModemManager.service.d
cat > /etc/systemd/system/ModemManager.service.d/override.conf <<'EOF'
[Service]
Environment=LD_LIBRARY_PATH=/opt/mm-patched/lib/aarch64-linux-gnu
ExecStart=
ExecStart=/opt/mm-patched/sbin/ModemManager --debug
EOF
systemctl daemon-reload
systemctl restart ModemManager
sleep 2
systemctl is-active ModemManager
echo "=== version check ==="
/opt/mm-patched/sbin/ModemManager --version 2>&1 | head -2
echo "=== wait modem ==="
i=0
while [ $i -lt 90 ]; do
  if mmcli -m 0 >/dev/null 2>&1; then break; fi
  i=$((i+1)); sleep 1
done
echo "waited $i s"
sleep 8
echo "=== loc status ==="
mmcli -m 0 --location-status 2>&1
echo "=== enable gps-nmea + gps-raw ==="
mmcli -m 0 --location-enable-gps-nmea 2>&1
mmcli -m 0 --location-enable-gps-raw 2>&1
echo "=== loc status after ==="
mmcli -m 0 --location-status 2>&1
echo "=== monitor 15s ==="
timeout 15 mmcli -m 0 --location-monitor 2>&1
echo "=== journal loc lines ==="
journalctl -u ModemManager --no-pager --since "-1 minutes" 2>/dev/null | grep -iE "loc|nmea|gps|GeneralError" | tail -25
echo "=== DONE ==="
