#!/bin/bash
R="/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers"
echo "=== volume controls now ==="
for c in "EAR_PA Volume" "RX_RX0 Digital Volume" "RX_RX0 Mix Digital Volume" "RX HPH Mode" "HPHL Volume" "HPHR Volume"; do
  amixer -c 0 cget name="$c" 2>/dev/null | grep -E "name=|values=" | tr '\n' ' '; echo
done
echo
echo "=== set vendor handset path + max volumes ==="
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX_EAR Mode Switch' 1 >/dev/null
amixer -c 0 cset name='RDAC3_MUX' 'RX1' >/dev/null
amixer -c 0 cset name='EAR_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR Switch' 1 >/dev/null
amixer -c 0 cset name='CLSH PA Switch' 1 >/dev/null
amixer -c 0 cset name='EAR_PA Volume' 0 >/dev/null
amixer -c 0 cset name='RX_RX0 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_RX0 Mix Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_RX1 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null
echo "done"
echo "=== codec EAR/hph regs ==="
grep -iE "^(344e|344f|3450|300a|300b|30d3|30d6):" "$R"
echo
echo "=== play 8s ==="
pkill -f "aplay -D hw:0,0" 2>/dev/null; sleep 0.3
aplay -D hw:0,0 /tmp/long.wav /tmp/long.wav 2>&1 | tail -2
echo "=== after-play DAPM ==="
B="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
head -1 "$B/audio-codec-0/dapm/EAR" 2>/dev/null
head -1 "$B/3200000.rxmacro/dapm/RX AIF1 PB" 2>/dev/null
