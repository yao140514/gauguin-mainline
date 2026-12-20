#!/bin/sh
echo "=== alsa state 文件 ==="
ls -l /var/lib/alsa/ 2>/dev/null
ls -l /var/lib/alsa/asound.state 2>/dev/null | head
echo
echo "=== 是否有 restore 服务 ==="
ps w 2>/dev/null | grep -i 'alsa\|pipewire\|pulse' | grep -v grep | head -10
echo
echo "=== RX HPH Mode 在 state 文件中的记录 ==="
grep -A3 -B3 'RX HPH Mode' /var/lib/alsa/asound.state 2>/dev/null | head -20
echo
echo "=== 所有已开启(on)的 switch/枚举值（精简） ==="
amixer -c 0 contents 2>/dev/null | awk '/^numid/{name=$0} /^  : values=/{print name" => "$0}' | grep -viE "values=0$|values=off$|values=Off" | head -80
