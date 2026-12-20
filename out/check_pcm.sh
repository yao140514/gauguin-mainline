#!/bin/sh
# 查看声卡 PCM 与可用播放工具
echo "=== /proc/asound/pcm ==="
cat /proc/asound/pcm 2>/dev/null
echo "=== card0 devices ==="
ls /proc/asound/card0/ 2>/dev/null
echo "=== snd nodes ==="
ls /dev/snd/
echo "=== tools ==="
for t in aplay amixer alsactl speaker-test pw-play paplay gst-launch-1.0; do command -v $t 2>/dev/null || echo "missing: $t"; done
echo "=== dmesg wcd/swr/asoc errors ==="
dmesg | grep -iE 'wcd|swr|soundwire|asoc|jack|wcd937|rx_macro|tx_macro' | tail -25
