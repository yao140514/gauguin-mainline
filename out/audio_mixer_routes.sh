#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 含 MultiMedia1 的控制 ==="
amixer -c 0 scontrols | grep -i "MultiMedia1" | head -30
echo "=== CODEC_DMA / RX_CODEC / TX_CODEC 相关 ==="
amixer -c 0 scontrols | grep -iE "CODEC_DMA|RX_CODEC|TX_CODEC|WCD" | head -40
echo "=== EAR/HPH/CLSH 相关 ==="
amixer -c 0 scontrols | grep -iE "EAR|HPH|CLSH|SPK" | head -30
echo AUDIO_MIXER_ROUTES_DONE
'
echo RC=$?
