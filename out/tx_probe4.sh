#!/bin/sh
echo "=== dmesg tail 60 ==="
dmesg | tail -60
echo "=== dapm file head ==="
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
ls -la "$CARD/3220000.txmacro/" 2>&1
wc -l "$CARD/3220000.txmacro/dapm" 2>&1
head -40 "$CARD/3220000.txmacro/dapm" 2>&1
echo "=== codec dapm grep AMIC/ADC ==="
grep -nE 'AMIC|ADC|MIC BIAS' "$CARD/audio-codec-0/dapm" 2>&1 | head -40
echo "=== routing dapm ==="
ls -la "$CARD" 2>&1 | head -30
