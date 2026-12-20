#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== RX_CODEC_DMA / CODEC_DMA_RX 控制 ==="
amixer -c 0 scontrols | grep -iE "CODEC_DMA_RX|RX_CODEC|RX_0|RX_1" | head -30
echo "=== 所有含 Audio Mixer 的控制（部分） ==="
amixer -c 0 scontrols | grep -i "Audio Mixer MultiMedia1" | head -20
echo "=== 几个关键控件值 ==="
for n in "EAR_RDAC" "EAR_PA" "RX_EAR Mode" "CLSH PA" "HPHL" "HPH Type"; do
  echo "--- $n"; amixer -c 0 cget "name=\"$n\"" 2>&1 | head -6
done
echo AUDIO_MIXER_ROUTES2_DONE
'
echo RC=$?
