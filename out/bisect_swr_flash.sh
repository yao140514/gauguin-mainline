#!/bin/bash
# 刷入 variant B（boot-apps37-swr.img）并重启
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'sh /root/flash_boot_dd.sh /root/boot-apps37-swr.img && sync && reboot' 2>&1 || true
echo "FLASH_ISSUED at $(date +%T)"
