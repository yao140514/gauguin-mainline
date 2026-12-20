#!/bin/sh
# 检查 ADSP 崩溃循环下声卡是否仍然存在（只读）
echo "=== uptime ==="
uptime
echo "=== card ==="
cat /proc/asound/cards
ls /dev/snd/
echo "=== crash count since boot ==="
dmesg | grep -c 'crash detected in adsp'
echo "=== last crash ==="
dmesg | grep 'fatal error' | tail -2
echo "=== card errors? ==="
dmesg | grep -iE 'asoc|snd|sound' | tail -10
echo "=== pipewire user session ==="
id yao14 2>/dev/null
ls /run/user/ 2>/dev/null
