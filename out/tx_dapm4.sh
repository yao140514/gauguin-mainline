#!/bin/sh
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
echo "=== key txmacro/codec widget states (current) ==="
for w in "TX_AIF1 CAP" "TX_AIF1_CAP Mixer" "TX DEC1 MUX" "TX SMIC MUX1" "TX SWR_ADC2" "TX SWR_CLK" "TX_MCLK" "TX_SWR_CLK"; do
  printf "%-22s: " "$w"; head -c 120 "$CARD/3220000.txmacro/dapm/$w" 2>&1 | tr '\n' ' '; echo
done
for w in "ADC2" "ADC2 MUX" "ADC2_MIXER" "ADC2_OUTPUT" "AMIC3" "MIC BIAS3" "MIC BIAS2" "WCD AIF Capture"; do
  printf "codec %-18s: " "$w"; head -c 120 "$CARD/audio-codec-0/dapm/$w" 2>&1 | tr '\n' ' '; echo
done
for w in "MultiMedia1 Mixer" "MM_UL1"; do
  printf "routing %-16s: " "$w"; head -c 160 "$CARD/3000000.remoteproc:glink-edge:apr:service@8:routing/dapm/$w" 2>&1 | tr '\n' ' '; echo
done
for w in "TX_CODEC_DMA_TX_3" "TX_CODEC_DMA_TX_3 Capture"; do
  printf "afedai %-24s: " "$w"; head -c 160 "$CARD/3000000.remoteproc:glink-edge:apr:service@4:dais/dapm/$w" 2>&1 | tr '\n' ' '; echo
done
echo "=== swr2 state files ==="
ls "$CARD/3230000.soundwire/dapm" 2>/dev/null | head -20
for w in SWR_ADC2 SWR_MIC0; do head -c 160 "$CARD/3230000.soundwire/dapm/$w" 2>&1; done
echo "=== dmesg swr2 all ==="
dmesg | grep '3230000.soundwire' | tail -10
