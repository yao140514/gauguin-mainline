#!/bin/sh
systemctl stop ModemManager
sleep 2
pkill -f qmi-proxy 2>/dev/null
sleep 1
echo "=== units with qmi ==="
systemctl list-units --all --no-pager 2>/dev/null | grep -i qmi
echo "=== start manual qmi-proxy ==="
/usr/libexec/qmi-proxy -v 2>/dev/null &
sleep 1
ps aux 2>/dev/null | grep qmi-proxy | grep -v grep
for m in proxy direct; do
  echo "===== MODE $m ====="
  timeout 45 python3 -u /tmp/gps_proxy_test.py $m 2>&1 | grep -E "\[proxy-test|Error|Traceback" | head -20
  sleep 1
done
pkill -f qmi-proxy 2>/dev/null
systemctl start ModemManager
sleep 1
systemctl is-active ModemManager
echo "=== DONE ==="
