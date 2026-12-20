#!/bin/sh
echo "=== uname ==="
uname -a
echo "=== pcm ==="
ls /proc/asound/card0/ | grep -E '^pcm|^dai'
for f in /proc/asound/card0/pcm*/info; do echo "--- $f"; head -8 $f; done
echo "=== controls: TX/ADC/BIAS/Mixer-MM ==="
amixer -c 0 controls 2>/dev/null | grep -iE "ADC[0-9]|MIC BIAS|TX DEC|TX SMIC|TX_AIF|MultiMedia1 Mixer TX_CODEC|DMIC[0-9]|AMIC" | head -80
echo "=== cget selected ==="
for c in 'MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 'ADC2_MIXER Switch' 'ADC2 MUX' 'TX DEC1 MUX' 'TX SMIC MUX1' 'TX_AIF1_CAP Mixer DEC1' 'MIC BIAS1 Switch' 'MIC BIAS2 Switch' 'MIC BIAS3 Switch'; do
  echo "--- $c"; amixer -c 0 cget name="$c" 2>&1 | head -6
done
echo "=== asound.state ==="
ls -l /var/lib/alsa/asound.state 2>/dev/null
grep -c . /var/lib/alsa/asound.state 2>/dev/null
echo "=== debugfs asoc dapm ==="
find /sys/kernel/debug/asoc -maxdepth 3 2>/dev/null | head -40
echo "=== dmesg tail (last 30) ==="
dmesg | tail -30
