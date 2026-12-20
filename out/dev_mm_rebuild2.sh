#!/bin/sh
set -e
echo "=== ninja rebuild ==="
ninja -C /tmp/mm-build -j6 > /tmp/mm_ninja2.log 2>&1 || { tail -30 /tmp/mm_ninja2.log; exit 1; }
tail -2 /tmp/mm_ninja2.log
echo "=== install ==="
ninja -C /tmp/mm-build install > /tmp/mm_install2.log 2>&1 || { tail -20 /tmp/mm_install2.log; exit 1; }
echo "=== restart MM ==="
systemctl restart ModemManager
sleep 2
systemctl is-active ModemManager
i=0
while [ $i -lt 90 ]; do
  if mmcli -m 0 >/dev/null 2>&1; then break; fi
  i=$((i+1)); sleep 1
done
echo "modem ready after $i s"
echo "=== loc client registration? ==="
journalctl -u ModemManager --no-pager --since "-2 minutes" 2>/dev/null | grep -E "registered 'loc'|location capabilities|peek client" | head -5
echo "=== location status ==="
mmcli -m 0 --location-status 2>&1
echo "=== DONE ==="
