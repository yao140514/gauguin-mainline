#!/bin/bash
B="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
pkill -f "aplay -D hw:0,0" 2>/dev/null
sleep 0.3
aplay -D hw:0,0 /tmp/long.wav >/tmp/one.log 2>&1 &
AP=$!
sleep 1.0
echo "=== pcm status (playback) ==="
head -3 /proc/asound/card0/pcm0p/sub0/status
echo
echo "=== codec-0 DAPM ==="
for n in "WCD AIF Playback" "RX1" "RDAC3_MUX" "RDAC3" "EAR_RDAC" "EAR PGA" "EAR" "IN1_HPHL" "CLSH_H_PORT"; do
  f="$B/audio-codec-0/dapm/$n"; [ -e "$f" ] && echo "$n => $(head -1 "$f")"
done
echo
echo "=== rxmacro DAPM ==="
for n in "RX AIF1 PB" "RX_MACRO RX0 MUX" "RX_RX0" "RX INT0_1 MIX1 INP0" "RX INT0_1 MIX1" "RX INT0 DEM MUX" "RX INT0_1 INTERP" "RX_MCLK" "HPHL_OUT" "AUX_OUT"; do
  f="$B/3200000.rxmacro/dapm/$n"; [ -e "$f" ] && echo "$n => $(head -1 "$f")"
done
echo
echo "=== q6afe/q6asm DAPM (aiF) ==="
for d in "$B"/*/dapm; do
  c=$(basename $(dirname "$d"))
  case "$c" in *service@4*|*service@7*) for n in "RX_CODEC_DMA_RX_0" "MultiMedia1"; do f="$d/$n"; [ -e "$f" ] && echo "$c/$n => $(head -1 "$f")"; done;; esac
done
kill $AP 2>/dev/null
wait 2>/dev/null
echo "=== aplay log ==="
cat /tmp/one.log
