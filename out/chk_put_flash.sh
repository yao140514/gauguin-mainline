#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== mainline rx_hph_mode_put full ==="
sed -n '1268,1305p' $K/sound/soc/codecs/wcd937x.c
echo "=== device flash script ==="
ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56 '
ls -la /root/ 2>/dev/null | head -30
echo "--- flash_boot_dd ---"
cat /root/flash_boot_dd.sh 2>/dev/null || echo "NO flash_boot_dd.sh"
echo "--- root fs space ---"
df -h / /tmp 2>/dev/null
echo "--- boot part ---"
ls -la /dev/disk/by-partlabel/boot 2>/dev/null
cat /proc/cmdline 2>/dev/null | head -2
'
echo CHK_PUT_FLASH_DONE
