#!/bin/sh
# 查看 dmesg 音频路由/矩阵相关日志 + watchdog 来源
echo "=== Q6RT/q6adm/matrix ==="
dmesg | grep -iE "Q6RT|q6adm|routing|DSP returned|matrix|q6routing" | tail -40
echo "=== watchdog count & first ==="
dmesg | grep -c "watchdog0"
dmesg | grep "watchdog" | head -5
echo "=== watchdog devices ==="
ls -l /dev/watchdog* 2>&1
cat /sys/class/watchdog/watchdog0/identity /sys/class/watchdog/watchdog0/state 2>&1
echo "=== dapm summary grep ==="
grep -c "On" "/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G/dapm" 2>/dev/null
echo "=== DONE ==="
