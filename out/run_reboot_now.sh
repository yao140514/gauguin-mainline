#!/bin/bash
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
$SSH 'ls -la /sbin/reboot /usr/sbin/reboot 2>&1; (/sbin/reboot -f 2>&1 || systemctl reboot -f 2>&1 || echo b > /proc/sysrq-trigger) ' 2>&1 | tail -5
echo "reboot cmd sent rc=$?"
for i in 1 2 3 4 5 6 7 8; do
  sleep 4
  if ping -c 1 -W 1 192.168.0.56 >/dev/null 2>&1; then echo "ping ok at $((i*4))s"; else echo "no ping at $((i*4))s"; fi
done
echo RUN_REBOOT_NOW_DONE
