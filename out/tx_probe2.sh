#!/bin/sh
echo "=== enum values ==="
for c in 'TX DEC1 MUX' 'TX SMIC MUX1' 'ADC2 MUX' 'ADC2_MIXER' 'ADC1_MIXER' 'DMIC1_MIXER' 'MIC BIAS1' 'MIC BIAS2' 'MIC BIAS3'; do
  echo "--- $c"
  amixer -c 0 cget name="$c" 2>&1 | head -8
done
echo "=== asound.state relevant ==="
grep -n -A3 -E "name='(MultiMedia1 Mixer TX_CODEC|RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1|TX DEC1 MUX|TX SMIC MUX1|ADC2_MIXER|ADC2 MUX|TX_AIF1_CAP Mixer DEC1)'" /var/lib/alsa/asound.state 2>/dev/null | head -60
echo "=== dmesg current tail 15 ==="
dmesg | tail -15
