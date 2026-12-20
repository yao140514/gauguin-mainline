#!/bin/bash
# 立即回退稳定版 apps32（boot-apps32-sound2.img）并重启
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'sh /root/flash_boot_dd.sh /root/boot-apps32-sound2.img && sync && reboot' 2>&1 || true
echo "ROLLBACK_ISSUED at $(date +%T)"
