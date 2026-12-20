#!/bin/sh
# 检查声音卡注册与 q6dsp 状态（只读）
echo "=== /proc/asound ==="
cat /proc/asound/cards 2>/dev/null
ls /dev/snd 2>/dev/null
echo "=== dmesg sound ==="
dmesg | grep -iE 'asoc|snd|sound|q6|apr|qcom_apr|q6dsp|apr_audio' | grep -v 'snd-usb-audio' | tail -40
echo "=== aplay? pactl ==="
command -v aplay
pactl info 2>&1 | head -12
echo "=== cards in pipewire? ==="
su - yao14 -c 'pactl list short cards' 2>/dev/null || pactl list short cards 2>&1 | head -5
