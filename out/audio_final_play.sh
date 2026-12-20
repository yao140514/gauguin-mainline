#!/bin/sh
echo "=== interrupts (pdm/wcd937x) ==="
grep -iE "pdm|wcd937x" /proc/interrupts
echo
echo "=== 重新播放 10 秒给用户听（听筒 /tmp/t9.wav）==="
aplay -D hw:0,0 /tmp/t9.wav >/dev/null 2>&1
echo "play done rc=$?"
echo "=== interrupts after ==="
grep -iE "pdm|wcd937x" /proc/interrupts
