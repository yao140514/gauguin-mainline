#!/bin/sh
# 观察 90 秒 ADSP 是否继续崩溃（只读）
cat /sys/kernel/debug/remoteproc/remoteproc0/crash
sleep 30
echo "t+30: $(cat /sys/kernel/debug/remoteproc/remoteproc0/crash)"
sleep 30
echo "t+60: $(cat /sys/kernel/debug/remoteproc/remoteproc0/crash)"
sleep 30
echo "t+90: $(cat /sys/kernel/debug/remoteproc/remoteproc0/crash)"
echo "=== last dmesg ==="
dmesg | grep -iE 'crash|fatal|stalled' | tail -6
echo "=== wlan ==="
ip -br link show wlan0
