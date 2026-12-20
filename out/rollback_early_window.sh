#!/bin/bash
# 重启后早期窗口：一旦 ssh 可用立即刷回 apps32 并重启
LOG=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/rollback_early_window.log
{
  echo "=== $(date +%T) 开始等待 ssh 窗口 ==="
  ok=0
  for i in $(seq 1 120); do
    if ssh -o ConnectTimeout=2 -o BatchMode=yes -o StrictHostKeyChecking=no root@192.168.0.56 'sh /root/flash_boot_dd.sh /root/boot-apps32-sound2.img && sync && reboot'; then
      echo "=== $(date +%T) FLASH_OK 已发出 reboot ==="
      ok=1
      break
    fi
    sleep 1
  done
  [ "$ok" = "1" ] || echo "=== $(date +%T) 未能捕捉到 ssh 窗口 ==="
} >> "$LOG" 2>&1
