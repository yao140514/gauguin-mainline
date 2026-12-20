#!/bin/bash
echo "等待设备重启 $(date +%T)"
sleep 20
for i in $(seq 1 40); do
  OUT=$(timeout 8 ssh -o ConnectTimeout=5 -o BatchMode=yes root@192.168.0.56 'echo SSH_BACK; date +%T; uptime' 2>/dev/null)
  if echo "$OUT" | grep -q SSH_BACK; then
    echo "SSH_BACK $(date +%T)"
    echo "$OUT"
    break
  fi
  sleep 5
done
echo "=== 状态 ==="
timeout 20 ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
uptime; cat /proc/loadavg
echo "--- hexagonrpcd binary ---"
ls -la /usr/local/bin/hexagonrpcd*
strings /usr/local/bin/hexagonrpcd 2>/dev/null | grep -c "Writable overlay"
echo "--- services ---"
systemctl is-active hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd
echo "--- build dir ---"
ls -la /root/ssc-build/hexagonrpc-pr31/_build/hexagonrpcd/hexagonrpcd 2>/dev/null
ls -la /var/lib/hexagonrpcd 2>/dev/null
' 2>&1 | head -30
echo WAIT_REBOOT_DONE
