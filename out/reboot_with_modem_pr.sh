#!/bin/bash
# 修正属主并重启设备，等待 WiFi/SSH 起来
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'chown -R root:root /lib/firmware/qcom/modem_pr; sync; reboot' 2>&1 || true
echo "REBOOT_ISSUED at $(date +%T)"
# 等待重连
for i in $(seq 1 40); do
  sleep 3
  if ssh -o ConnectTimeout=3 -o BatchMode=yes root@192.168.0.56 'echo SSH_OK' 2>/dev/null | grep -q SSH_OK; then
    echo "SSH_BACK at $(date +%T)"
    break
  fi
done
echo "WAIT_DONE"
