#!/bin/sh
echo "=== boot partlabel ==="; ls -l /dev/disk/by-partlabel/ | grep -E "boot|dtbo" ; readlink -f /dev/disk/by-partlabel/boot
echo "=== root files ==="; ls -l /root/*.img /root/*.sh 2>/dev/null | head -20
echo "=== amixer controls (grep TERT/MI2S) ==="; amixer -c 0 controls 2>/dev/null | grep -iE "TERT|MI2S" | head -20
echo "=== card0 dais ==="; grep -iE "mi2s|dai" /proc/asound/card0/pcm0p/info 2>/dev/null | head
echo "=== dt labels sound/q6afe ==="; ls /proc/device-tree/soc/ | head -30
echo "=== done ==="
