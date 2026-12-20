#!/bin/bash
# 上传 boot-apps38-volume.img → 刷机 → 重启 → 等 SSH 回来
scp -o ConnectTimeout=10 /home/yao14/gauguin/out/boot.img root@192.168.0.56:/root/boot-apps38-volume.img || { echo SCP_FAIL; exit 1; }
echo "=== 设备端 sha256 校验 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'sha256sum /root/boot-apps38-volume.img'
echo "=== 刷机 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'sh /root/flash_boot_dd.sh /root/boot-apps38-volume.img && sync && reboot' 2>&1 || true
echo "FLASH_ISSUED $(date +%T)"
for i in $(seq 1 40); do
  sleep 3
  if ssh -o ConnectTimeout=3 -o BatchMode=yes root@192.168.0.56 'echo SSH_OK' 2>/dev/null | grep -q SSH_OK; then
    echo "SSH_BACK $(date +%T)"
    break
  fi
done
echo DEPLOY_DONE
