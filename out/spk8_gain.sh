#!/bin/sh
echo "=== controls ==="
amixer -c 0 controls | grep -iE "PCM Volume|Analog PCM|Digital PCM|Soft Ramp|Amp Gain|DSP1"
for c in "Digital PCM Volume" "Analog PCM Volume"; do
  echo "--- cget $c"; amixer -c 0 cget name="$c" 2>&1 | head -8
done
echo "=== try set ==="
amixer -c 0 cset name='Digital PCM Volume' 0dB 2>&1 | tail -2
amixer -c 0 cset name='Analog PCM Volume' 0dB 2>&1 | tail -2
R=/sys/kernel/debug/regmap/0-0040/registers
echo "=== regmap after gain set ==="
grep -E "^(0006000|0006c04|0002014|0010010|0002c04):" $R
echo "=== play 6s ==="
aplay -D plughw:0,0 /tmp/t440.wav >/tmp/aplay.log 2>&1 &
APID=$!
sleep 3
echo "=== during regmap ==="
grep -E "^(0006000|0006c04|0002014|0010010|0002c04):" $R
echo "=== during dmesg ==="
dmesg | tail -5
sleep 5
wait $APID; echo "aplay rc=$?"; cat /tmp/aplay.log
echo "=== SOUND5_DONE ==="
