#!/bin/sh
echo "=== gst ==="
amixer -c 0 cget name='Digital PCM Volume' 2>&1 | grep -E "values|dBminmax"
amixer -c 0 cget name='Analog PCM Volume' 2>&1 | grep -E "values|dBscale"
echo "=== regmap ==="
grep -E "^(0006000|0006c04):" /sys/kernel/debug/regmap/0-0040/registers
echo "=== set 0dB again and cget ==="
amixer -c 0 cset name='Digital PCM Volume' 0dB >/dev/null 2>&1
amixer -c 0 cset name='Analog PCM Volume' 0dB >/dev/null 2>&1
amixer -c 0 cget name='Digital PCM Volume' 2>&1 | grep -E "values"
amixer -c 0 cget name='Analog PCM Volume' 2>&1 | grep -E "values"
grep -E "^(0006000|0006c04):" /sys/kernel/debug/regmap/0-0040/registers
echo "=== store ==="
alsactl store 2>&1
grep -n -A2 "Digital PCM Volume'\|Analog PCM Volume'" /var/lib/alsa/asound.state | head -12
echo DONE
