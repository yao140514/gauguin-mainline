#!/bin/bash
echo "=== mixer check ==="
for c in "RX_MACRO RX0 MUX" "RX INT0_1 MIX1 INP0" "RX INT0 DEM MUX" "RX_EAR Mode Switch" "HPHL Switch" "RDAC3_MUX" "EAR_RDAC Switch" "RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1"; do
  v=$(amixer -c 0 cget name="$c" 2>/dev/null | tr '\n' ' ')
  echo "[$c] $v"
done
echo "=== playing 6s wav with default buffer ==="
( aplay -D hw:0,0 /tmp/long.wav > /tmp/aplay.out 2>&1; echo "aplay_rc=$?" >> /tmp/aplay.out ) &
AP=$!
for i in 1 2 3 4 5 6; do
  sleep 1
  echo "--- status t=${i}s"
  cat /proc/asound/card0/pcm0p/sub0/status 2>/dev/null | head -20
done
wait $AP
echo "=== aplay output ==="
cat /tmp/aplay.out
echo "=== dmesg tail ==="
dmesg | tail -8
