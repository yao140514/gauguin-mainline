#!/bin/sh
# 用法: tone_test.sh <RX HPH Mode名> [时长秒] [频率Hz]
MODE="$1"
DUR="${2:-10}"
FREQ="${3:-440}"

for c in wireplumber pipewire pipewire-pulse; do
  for p in $(pgrep -x "$c" 2>/dev/null); do kill -STOP "$p" 2>/dev/null; done
done

amixer -c 0 cset name='RX HPH Mode' "$MODE" 2>&1 | tail -1
amixer -c 0 cset name='RX_HPH PWR Mode' 'LOHIFI' 2>&1 | tail -1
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

printf "RX HPH Mode: "; amixer -c 0 cget name='RX HPH Mode' | grep -E "values=|item0=" | tail -1

rm -f /tmp/tone.wav
python3 - "$DUR" "$FREQ" <<'PY'
import sys, wave, struct, math
dur=int(sys.argv[1]); f=int(sys.argv[2])
w = wave.open('/tmp/tone.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*dur):
    v=int(14000*math.sin(2*math.pi*f*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
print("wav ok", dur, "s", f, "Hz")
PY

REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
echo "PLAY_START $(date +%T)"
aplay -D hw:0,0 /tmp/tone.wav >/tmp/aptone.log 2>&1 &
P=$!
sleep 2
echo "--- during play codec ---"
grep -E '^(3008|3009|3098|3099|30af|3133|3136|3138|3465|3466|346c|346f):' $REG | tr '\n' ' '; echo
wait $P
echo "PLAY_END rc=$?"
cat /tmp/aptone.log

for c in wireplumber pipewire pipewire-pulse; do
  for p in $(pgrep -x "$c" 2>/dev/null); do kill -CONT "$p" 2>/dev/null; done
done
echo TONE_TEST_DONE
