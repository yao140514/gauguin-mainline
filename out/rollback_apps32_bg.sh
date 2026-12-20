#!/bin/bash
# 后台回退 apps32（带日志文件，供轮询查看进度）
LOG=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/rollback_apps32_bg.log
{
  echo "=== $(date +%T) 开始回退 apps32 ==="
  timeout 600 ssh -o ConnectTimeout=10 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o BatchMode=yes root@192.168.0.56 'date; sh /root/flash_boot_dd.sh /root/boot-apps32-sound2.img && sync && reboot'
  echo "=== $(date +%T) ssh 返回 rc=$? ==="
} >> "$LOG" 2>&1
