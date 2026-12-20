#!/bin/sh
echo "=== install strace ==="
timeout 90 apt-get install -y strace >/tmp/apt_strace2.log 2>&1; echo "apt rc=$?"; which strace
echo "=== setup TX mixers ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Volume' 10 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
echo "=== strace arecord ==="
timeout 8 strace -f -tt -e trace=ioctl,read,write,openat -o /tmp/arec7.strace arecord -D plughw:0,0 -f S16_LE -r 48000 -c 1 -d 3 /tmp/rec7.wav >/tmp/arec7.log 2>&1
echo "rc=$?"; tail -2 /tmp/arec7.log
echo "=== errno lines in strace ==="
grep -nE "= -1 E" /tmp/arec7.strace | tail -15
echo "=== snd ioctls tail ==="
grep -nE "/dev/snd|SNDRV|read\(" /tmp/arec7.strace | tail -25
echo "=== strace tail 15 ==="
tail -15 /tmp/arec7.strace
amixer -c 0 cset name='ADC2 Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 0 >/dev/null 2>&1
echo TX7_DONE
