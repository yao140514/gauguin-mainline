#!/bin/sh
# 检查设备蓝牙/音频用户态工具现状（只读）
echo "=== bluetooth ==="
ls /sys/class/bluetooth/ 2>/dev/null
hciconfig -a 2>&1 | head -20
echo "=== audio userspace tools ==="
for t in aplay arecord amixer alsactl pipewire wireplumber pulseaudio pactl bluetoothctl bluez-test-device; do
	command -v $t 2>/dev/null || echo "missing: $t"
done
echo "=== alsa libs ==="
ls /usr/lib/aarch64-linux-gnu/libasound* 2>/dev/null | head -3
echo "=== alsa ucm ==="
ls /usr/share/alsa/ucm2/ 2>/dev/null | head -5
echo "=== systemd audio services ==="
systemctl list-units --type=service --all 2>/dev/null | grep -iE 'pipewire|wireplumber|bluetooth|pulse' | head -10
echo "=== dmesg BT ==="
dmesg | grep -iE 'bluetooth|hci0|qca' | tail -8
