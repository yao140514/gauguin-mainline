#!/bin/sh
# #144 补充诊断：dmesg 全量 + regulator + 44.1k/单声道 测试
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

gen_wav() {
python3 - "$1" "$2" "$3" "$4" <<'PY'
import sys, wave, struct, math
path=sys.argv[1]; sr=int(sys.argv[2]); ch=int(sys.argv[3]); dur=int(sys.argv[4])
w = wave.open(path,'wb'); w.setnchannels(ch); w.setsampwidth(2); w.setframerate(sr)
fr=bytearray()
for i in range(sr*dur):
    v=int(14000*math.sin(2*math.pi*440*i/sr))
    if ch==2: fr+=struct.pack('<hh',v,v)
    else: fr+=struct.pack('<h',v)
w.writeframes(bytes(fr)); w.close()
PY
}

echo "##### TEST 1: 48k stereo (baseline) #####"
gen_wav /tmp/t48s.wav 48000 2 6
dmesg -c >/dev/null 2>&1
aplay -D hw:0,0 /tmp/t48s.wav >/tmp/ap48s.log 2>&1 &
P=$!
sleep 2
echo "--- status ---"; grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status
echo "--- regulators ---"
grep -iE "l11a|l14a|bob" /sys/kernel/debug/regulator/regulator_summary 2>/dev/null | head -12
echo "--- regs ---"
grep -E '^(3008|3009|3133|3138):' /sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers | tr '\n' ' '; echo
wait $P
echo "--- dmesg during 48k ---"
dmesg | grep -iE "Q6|AFE|q6|apr|error|fail|warn" | tail -25

echo "##### TEST 2: 44.1k stereo #####"
gen_wav /tmp/t44s.wav 44100 2 6
dmesg -c >/dev/null 2>&1
aplay -D hw:0,0 /tmp/t44s.wav >/tmp/ap44s.log 2>&1 &
P=$!
sleep 2
echo "--- status ---"; grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status
wait $P
echo "ap rc=$? log: $(cat /tmp/ap44s.log | tail -2)"
echo "--- dmesg during 44.1k ---"
dmesg | grep -iE "Q6|error|fail|warn" | tail -15

echo "##### TEST 3: 48k mono #####"
gen_wav /tmp/t48m.wav 48000 1 6
dmesg -c >/dev/null 2>&1
aplay -D hw:0,0 /tmp/t48m.wav >/tmp/ap48m.log 2>&1 &
P=$!
sleep 2
echo "--- status ---"; grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status
wait $P
echo "ap rc=$? log: $(cat /tmp/ap48m.log | tail -2)"
echo "--- dmesg during 48k mono ---"
dmesg | grep -iE "Q6|error|fail|warn" | tail -10

for c in wireplumber pipewire pipewire-pulse; do
  for p in $(pgrep -x "$c" 2>/dev/null); do kill -CONT "$p" 2>/dev/null; done
done
echo DIAG144B_DONE
