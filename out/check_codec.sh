#!/bin/sh
# 检查内部音频 codec 探测情况
echo "=== cards ==="
cat /proc/asound/cards 2>/dev/null
echo "=== snd dmesg ==="
dmesg | grep -iE 'wcd|swr|macro|soundwire|asoc|snd|sound' | tail -40
echo "=== platform devices ==="
ls /sys/bus/platform/devices/ | grep -iE 'soundwire|macro|codec|audio' | head
echo "=== sdw ==="
ls /sys/bus/soundwire/devices/ 2>/dev/null | head -20
