#!/bin/sh
echo "=== pinctrl dirs ==="; ls /sys/kernel/debug/pinctrl/ 2>/dev/null
for d in /sys/kernel/debug/pinctrl/*; do
  r=$(grep -E "pin (60|72|73|74) " "$d/pinmux-pins" 2>/dev/null)
  [ -n "$r" ] && { echo "--- $d"; echo "$r"; }
done
echo "=== cs35l41 regs idle vs during playback ==="
cat /sys/kernel/debug/regmap/0-0040/registers > /tmp/cs_idle.txt 2>/dev/null
( aplay -D plughw:0,0 /tmp/t440.wav >/dev/null 2>&1 ) &
sleep 0.8
cat /sys/kernel/debug/regmap/0-0040/registers > /tmp/cs_play.txt 2>/dev/null
echo "--- diff:"
diff /tmp/cs_idle.txt /tmp/cs_play.txt | head -40
wait
echo DIAG5_DONE
