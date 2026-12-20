#!/bin/bash
B="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
ls -la /tmp/t6.wav 2>/dev/null || cp /tmp/t5.wav /tmp/t6.wav 2>/dev/null
echo "=== play 6s (headphones) ==="
aplay -D hw:0,0 /tmp/t6.wav > /tmp/ap_hp.log 2>&1 &
AP=$!
sleep 1.2
echo "=== DAPM codec-0 ==="
for n in "RX1" "RX2" "RDAC1" "RDAC2" "HPHL_RDAC" "HPHR_RDAC" "HPHL PGA" "HPHR PGA" "HPHL" "HPHR" "EAR" "IN1_HPHL" "IN2_HPHR"; do
  f="$B/audio-codec-0/dapm/$n"; [ -e "$f" ] && echo "$n => $(head -1 "$f")"
done
echo "=== DAPM rxmacro (INT0/INT1) ==="
for n in "RX INT0_1 MIX1 INP0" "RX INT0 DEM MUX" "HPHL_OUT" "RX_MACRO RX1 MUX" "RX INT1_1 MIX1 INP0" "RX INT1 DEM MUX" "HPHR_OUT" "RX_RX1"; do
  f="$B/3200000.rxmacro/dapm/$n"; [ -e "$f" ] && echo "$n => $(head -1 "$f")"
done
wait $AP
echo "=== aplay ==="
cat /tmp/ap_hp.log
echo "=== dmesg tail ==="
dmesg | tail -6
