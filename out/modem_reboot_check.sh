#!/bin/bash
S="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
echo "=== device files:"
$S 'find /lib/firmware/qcom/modem_pr -type f | wc -l'
$S 'sync; (sleep 1; reboot) >/dev/null 2>&1 &' >/dev/null 2>&1
sleep 45
for i in $(seq 1 25); do
  r=$($S 'echo READY' 2>/dev/null)
  if [ "$r" = "READY" ]; then echo "SSH_BACK try=$i"; break; fi
  sleep 4
done
echo "=== uptime"
$S 'cat /proc/uptime'
echo "=== mmcli"
$S 'mmcli -m 0 2>&1 | head -48'
echo "=== ip"
$S 'ip -br addr | grep -vE "^lo" | head -10'
