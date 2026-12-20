#!/bin/sh
echo "=== init 与 alsa 相关服务 ==="
cat /proc/1/comm
ls -l --full-time /var/lib/alsa/asound.state
ls /etc/init.d/ 2>/dev/null | head -20
systemctl list-units --type=service --all 2>/dev/null | grep -i alsa | head
echo
echo "=== 启动日志中 alsa ==="
dmesg | grep -i alsa | head
echo
echo "=== vendor rx_hph_mode_put 对照 ==="
grep -n 'wcd937x_rx_hph_mode_put' -A30 /home/yao14/gauguin/src/techpack/audio/asoc/codecs/wcd937x/wcd937x.c | head -40
