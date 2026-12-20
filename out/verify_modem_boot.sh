#!/bin/bash
S="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
$S 'sync; (sleep 1; reboot) >/dev/null 2>&1 &' >/dev/null 2>&1
sleep 45
for i in $(seq 1 25); do
  r=$($S 'echo READY' 2>/dev/null)
  if [ "$r" = "READY" ]; then echo "SSH_BACK try=$i"; break; fi
  sleep 4
done
IP=""
for i in $(seq 1 75); do
  ip=$($S 'ip -br addr show qmapmux0.0 2>/dev/null' 2>/dev/null)
  if echo "$ip" | grep -q 'inet '; then IP="$ip"; echo "DATA_IP try=$i"; break; fi
  sleep 4
done
echo "=== uptime"
$S 'cat /proc/uptime'
echo "=== svc"
$S 'systemctl is-active modem-data.service 2>&1'
echo "=== mm state"
$S 'mmcli -m 0 2>&1 | awk "/state:/ || /access tech/ || /operator name/"'
echo "=== qmapmux"
$S 'ip -br addr show qmapmux0.0 2>&1'
echo "=== route"
$S 'ip route 2>&1 | grep -E "qmapmux|default"'
echo "=== ping"
$S 'ping -c 2 -W 4 -I qmapmux0.0 223.5.5.5 2>&1 | tail -2'
echo VERIFY_MODEM_BOOT_DONE
