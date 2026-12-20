#!/bin/sh
# 回归检查：WiFi / IPA / ADSP / 音频（只读）
echo "=== WiFi ==="
ip -br link show wlan0 2>&1
iw dev wlan0 link 2>&1 | head -5
echo "=== IPA/RMNET ==="
ip -br addr show rmnet_ipa0 2>&1
dmesg | grep -iE 'IPA driver|modem running' | tail -3
echo "=== ADSP crash ==="
find /sys/kernel/debug -name '*crash*' 2>/dev/null | head -5
dmesg | grep -iE 'adsp|remoteproc' | tail -5
echo "=== sound ==="
ls /dev/snd 2>/dev/null || echo "no /dev/snd"
ls /proc/asound/cards 2>/dev/null && cat /proc/asound/cards
echo "=== usb ==="
ls /sys/class/usb_role/ 2>/dev/null
echo "=== touch ==="
ls /dev/input/ 2>/dev/null
echo "=== boot sha ==="
sha256sum /dev/disk/by-partlabel/boot
