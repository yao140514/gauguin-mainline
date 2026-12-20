#!/bin/sh
echo "=== uname ==="
uname -a
echo "=== cards ==="
cat /proc/asound/cards
echo "=== pcm list ==="
ls /proc/asound/card0/ | grep -E '^pcm|^dai' 
for f in /proc/asound/card0/pcm*/info; do echo "--- $f"; cat $f; done
echo "=== asoc cards ==="
ls /sys/kernel/debug/asoc/ 2>/dev/null
for d in /sys/kernel/debug/asoc/*; do echo "-- $d"; ls $d 2>/dev/null; done
echo "=== mixer controls matching mixer/TX/MM ==="
amixer -c 0 scontrols 2>/dev/null | grep -iE "Mixer|TX_CODEC|RX_CODEC" | sort
echo "=== mixer control names via contents (top few) ==="
amixer -c 0 cget name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 2>&1 | head -5
amixer -c 0 cget name='TX_CODEC_DMA_TX_3 Audio Mixer MultiMedia1' 2>&1 | head -5
echo "=== TX codec/macro controls ==="
amixer -c 0 scontrols 2>/dev/null | grep -iE "TX DEC|TX SMIC|TX_AIF|ADC|DMIC|MIC BIAS|AMIC" | sort
echo "=== dmesg audio tail ==="
dmesg | grep -iE "q6|asoc|wcd937|swr|soundwire|txmacro|lpass" | tail -60
