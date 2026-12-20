#!/bin/sh
# 检查 ADSP 音频侧 apr/q6 驱动绑定情况（只读）
echo "=== q6/apr dmesg ==="
dmesg | grep -iE 'q6|apr|apm|audio' | head -30
echo "=== apr bus ==="
ls /sys/bus/apr/devices/ 2>/dev/null
ls /sys/bus/apr/ 2>/dev/null
echo "=== rpmsg ==="
ls /sys/bus/rpmsg/devices/ 2>/dev/null
echo "=== platform q6 ==="
ls /sys/bus/platform/devices/ | grep -iE 'q6|sound|apr|adsp' | head -20
