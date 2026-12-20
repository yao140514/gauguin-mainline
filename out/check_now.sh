#!/bin/sh
# 设备当前状态快检
uptime
echo "=== card ==="
head -3 /proc/asound/cards 2>/dev/null
echo "=== modem state ==="
mmcli -m 0 2>&1 | grep -aiE 'state|power' | head -4
echo "=== adsp crash count ==="
dmesg | grep -c 'crash detected in adsp'
echo "=== wlan ==="
ip -br link show wlan0 2>&1 | head -2
