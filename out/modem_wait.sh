#!/bin/bash
S="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
for i in $(seq 1 24); do
  out=$($S 'mmcli -L 2>&1' 2>/dev/null)
  if echo "$out" | grep -q Modem; then echo "MODEM_APPEARED try=$i"; break; fi
  sleep 5
done
echo "=== uptime"; $S 'cat /proc/uptime'
echo "=== mmcli -L"; $S 'mmcli -L 2>&1'
echo "=== mmcli -m 0"; $S 'mmcli -m 0 2>&1 | sed -n 1,60p'
echo "=== journal tail"; $S 'journalctl -u ModemManager --no-pager -n 45 2>&1' | tail -32
