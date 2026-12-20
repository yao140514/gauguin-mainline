#!/bin/sh
echo "=== enable qmi-loc-gan ==="
systemctl daemon-reload
systemctl enable --now qmi-loc-gan.service
sleep 3
systemctl is-active qmi-loc-gan.service
journalctl -u qmi-loc-gan --no-pager -n 12
gpsfix
echo "=== normalize MM drop-in (no --debug) ==="
rm -f /etc/systemd/system/ModemManager.service.d/debug.conf
cat > /etc/systemd/system/ModemManager.service.d/override.conf <<'EOF'
[Service]
Environment=LD_LIBRARY_PATH=/opt/mm-patched/lib/aarch64-linux-gnu
ExecStart=
ExecStart=/opt/mm-patched/sbin/ModemManager
EOF
systemctl daemon-reload
systemctl restart ModemManager
sleep 18
echo "=== after MM restart ==="
systemctl is-active ModemManager qmi-loc-gan.service
i=0
while [ $i -lt 60 ]; do
  if mmcli -m 0 >/dev/null 2>&1; then break; fi
  i=$((i+1)); sleep 1
done
echo "modem ready after $i s"
mmcli -L
mmcli -m 0 2>&1 | grep -E "state:|access tech|signal quality" | head -5
journalctl -u qmi-loc-gan --no-pager -n 15
gpsfix
echo "=== DONE ==="
