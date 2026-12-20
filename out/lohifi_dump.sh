#!/bin/sh
# LOHIFI 播放中 dump 全量寄存器（wcd937x / rxmacro / swr master / slave）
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

rm -f /tmp/hp8.wav
python3 - <<'PY'
import wave, struct, math
w = wave.open('/tmp/hp8.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*8):
    v=int(14000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
PY

aplay -D hw:0,0 /tmp/hp8.wav >/tmp/apdump.log 2>&1 &
P=$!
sleep 2
cp /sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers /tmp/wcd_play_lo.txt 2>/dev/null
cp /sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers /tmp/rxmacro_play_lo.txt 2>/dev/null
cp /proc/asound/card0/pcm0p/sub0/status /tmp/pcm_play_lo.txt 2>/dev/null
grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status
wait $P
cat /tmp/apdump.log
wc -l /tmp/wcd_play_lo.txt /tmp/rxmacro_play_lo.txt

for c in wireplumber pipewire pipewire-pulse; do
  for p in $(pgrep -x "$c" 2>/dev/null); do kill -CONT "$p" 2>/dev/null; done
done
echo LOHIFI_DUMP_DONE
