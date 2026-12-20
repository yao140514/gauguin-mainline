#!/bin/sh
# #144 播放中完整诊断：DAPM + rxmacro 全表 + SWR + dmesg
for c in wireplumber pipewire pipewire-pulse; do
  for p in $(pgrep -x "$c" 2>/dev/null); do kill -STOP "$p" 2>/dev/null; done
done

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

rm -f /tmp/hpdiag.wav
python3 - <<'PY'
import wave, struct, math
w = wave.open('/tmp/hpdiag.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*8):
    v=int(14000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
PY

dmesg -c >/dev/null 2>&1
aplay -D hw:0,0 /tmp/hpdiag.wav >/tmp/apdiag.log 2>&1 &
P=$!
sleep 2

REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
RXR=/sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers
cp $REG /tmp/wcd_play_144.txt
cp $RXR /tmp/rxmacro_play_144.txt
grep -E "0x(1044|1090|1124|1134|1164|1224|1234|101c|105c):" /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers > /tmp/swr_master_144.txt
cp /sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers /tmp/slave_144.txt

echo "=== status ==="
grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status
echo "=== codec key ==="
grep -E '^(3008|3009|3098|3099|30af|3133|3136|3138|346c|346f):' $REG
echo "=== master ==="
cat /tmp/swr_master_144.txt
echo "=== slave key ==="
grep -E "^ *(102|103|120|122|130|132|220|222|230)	" /tmp/slave_144.txt
echo "=== rxmacro nonzero copied to /tmp/rxmacro_play_144.txt ==="
grep -vc ": 00000000" $RXR

echo "=== DAPM base ==="
B="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
ls "$B"
echo "--- codec-0 ---"
for n in IN1_HPHL IN2_HPHR CLS_H_PORT RX1 RX2 RDAC1 RDAC3_MUX RDAC3 EAR_RDAC EAR_PGA EAR HPHL_RDAC HPHL_PGA HPHL HPHR_RDAC HPHR_PGA HPHR; do
  f="$B/audio-codec-0/dapm/$n"
  if [ -e "$f" ]; then printf "%-10s %s\n" "$n" "$(head -1 "$f")"; fi
done
echo "--- rxmacro ---"
for n in "RX AIF1 PB" "RX_MACRO RX0 MUX" "RX_MACRO RX1 MUX" "RX_RX0" "RX_RX1" "RX INT0_1 MIX1 INP0" "RX INT0_1 MIX1" "RX INT0 DEM MUX" "RX INT0_1 INTERP" "HPHL_OUT" "RX INT1_1 MIX1 INP0" "RX INT1_1 MIX1" "RX INT1 DEM MUX" "RX INT1_1 INTERP" "HPHR_OUT" "RX_MCLK"; do
  f="$B/3200000.rxmacro/dapm/$n"
  if [ -e "$f" ]; then printf "%-20s %s\n" "$n" "$(head -1 "$f")"; fi
done

wait $P
echo "=== aplay ==="
cat /tmp/apdiag.log
echo "=== dmesg audio ==="
dmesg | grep -iE "WCDHWP|Q6EV|clash|underflow|SWRTP|SWRCMP|SWRPE" | tail -15

for c in wireplumber pipewire pipewire-pulse; do
  for p in $(pgrep -x "$c" 2>/dev/null); do kill -CONT "$p" 2>/dev/null; done
done
echo DIAG144_DONE
