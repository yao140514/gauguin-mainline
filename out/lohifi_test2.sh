#!/bin/sh
# LOHIFI 模式验证 v2（#142 枚举修复后）
for c in wireplumber pipewire pipewire-pulse; do
  for p in $(pgrep -x "$c" 2>/dev/null); do kill -STOP "$p" 2>/dev/null; done
done

REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
RXR=/sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers

echo "=== before ==="
amixer -c 0 cget name='RX HPH Mode' | tail -2

echo "=== set LOHIFI path ==="
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_LOHIFI' >/dev/null
amixer -c 0 cset name='RX_HPH PWR Mode' 'LOHIFI' >/dev/null
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1' >/dev/null
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX INT1 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX_COMP1 Switch' 0 >/dev/null
amixer -c 0 cset name='RX_COMP2 Switch' 0 >/dev/null
amixer -c 0 cset name='HPHL_COMP Switch' 0 >/dev/null
amixer -c 0 cset name='HPHR_COMP Switch' 0 >/dev/null
amixer -c 0 cset name='HPHL_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Volume' 0 >/dev/null
amixer -c 0 cset name='HPHR Volume' 0 >/dev/null
amixer -c 0 cset name='RX_RX0 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_RX1 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null

echo "=== after set ==="
printf "RX HPH Mode: "; amixer -c 0 cget name='RX HPH Mode' | grep -E "values=|item0=" | tail -1
printf "RX_HPH PWR Mode: "; amixer -c 0 cget name='RX_HPH PWR Mode' | grep -E "values=" | tail -1

echo "=== gen wav 12s ==="
rm -f /tmp/lo2.wav
python3 - <<'PY'
import wave, struct, math
w = wave.open('/tmp/lo2.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*12):
    v=int(14000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
print("wav ok")
PY

dmesg -C >/dev/null 2>&1
echo "=== play 12s ==="
aplay -D hw:0,0 /tmp/lo2.wav >/tmp/ap_lo2.log 2>&1 &
P=$!
sleep 2

echo "--- status ---"
grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status
echo "--- codec regs ---"
grep -E '^(3008|3009|3098|3099|30a4|30a8|30af|30bf|30d1|30d3|30d6|3133|3136|3138|313a|3408|3409|344e|3450|3465|3466|346c|346f):' $REG
echo "--- rxmacro regs ---"
grep -E '^(0*400|0*404|0*408|0*40c|0*418|0*440|0*480|0*484|0*488|0*48c|0*498|0*4c0):' $RXR
echo "--- slave DP1 ---"
grep -E "^ *(102|103|120|130)	" /sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
echo "--- master port1 ---"
grep -E "0x(1124|1134|1164|1224|1234):" /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
echo "--- dapm codec key ---"
B="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
for n in "RX1" "RDAC1" "RDAC3_MUX" "EAR_RDAC" "HPHL_RDAC" "HPHR_RDAC" "HPHL" "HPHR" "IN1_HPHL" "IN2_HPHR" "CLS_H_PORT"; do
  f="$B/audio-codec-0/dapm/$n"; [ -e "$f" ] && printf "%-12s => %s\n" "$n" "$(head -1 $f)"
done

sleep 3
echo "--- 2nd status ---"
grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status

wait $P
echo "--- aplay ---"
cat /tmp/ap_lo2.log
echo "--- dmesg ---"
dmesg | grep -iE 'clash|parity|underflow|fail|error|Q6EV|Q6TRIG' | tail -12

for c in wireplumber pipewire pipewire-pulse; do
  for p in $(pgrep -x "$c" 2>/dev/null); do kill -CONT "$p" 2>/dev/null; done
done
echo LOHIFI_TEST2_DONE
