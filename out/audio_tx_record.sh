#!/bin/sh
echo "=== 候选控件名 ==="
amixer -c 0 scontrols 2>/dev/null | grep -E "TX_CODEC_DMA|TX[0-9] MUX|BIAS" | sed 's/^/  /'
echo
echo "=== 配置 TX 单通道 (DEC1 <- ADC2 <- INP3) ==="
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' 2>&1 | tail -1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' 2>&1 | tail -1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 2>&1 | tail -1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 2>&1 | tail -1
amixer -c 0 cset name='ADC2 MUX' 'INP3' 2>&1 | tail -1
for b in "MIC BIAS1" "MIC BIAS2" "MIC BIAS3" "MIC BIAS4"; do
  amixer -c 0 cset name="$b" 1 >/dev/null 2>&1 && echo "  $b on"
done
amixer -c 0 cset name='TX_CODEC_DMA_TX_3 Audio Mixer MultiMedia1' 1 2>&1 | tail -1
echo
echo "=== 录音 3 秒 ==="
arecord -D hw:0,0 -f S16_LE -r 48000 -c 1 -d 3 /tmp/tx.wav 2>&1 | tail -3
echo "rc=$?"
ls -l /tmp/tx.wav 2>/dev/null
echo
echo "=== 样本统计(非零计数 / 最大绝对值) ==="
od -An -t d2 -j 44 /tmp/tx.wav 2>/dev/null | tr -s ' ' '\n' | grep -v '^$' | awk '{v=$1<0?-$1:$1; if(v>0)n++; if(v>m)m=v} END{printf "  nonzero=%d max=%d total=%d\n", n+0, m+0, NR}'
echo
echo "=== 录音后 dmesg ==="
dmesg | tail -8
