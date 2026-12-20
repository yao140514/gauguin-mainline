#!/bin/bash
echo "=== WSL: wcd937x Playback/AIF routes ==="
grep -n "Playback\|AIF1_PB\|SND_SOC_DAPM_AIF_OUT\|SND_SOC_DAPM_AIF_IN" /home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c | head -20
echo "=== 设备：RDAC3_MUX / 相关控件 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
amixer -c 0 scontrols | grep -iE "RDAC|EAR" | head -20
echo "--- RDAC3_MUX 取值 ---"
amixer -c 0 cget name=RDAC3_MUX 2>&1 | head -5
echo "--- EAR_RDAC Switch 取值 ---"
amixer -c 0 cget name="EAR_RDAC Switch" 2>&1 | head -5
echo "--- RX_EAR Mode? ---"
amixer -c 0 scontrols | grep -iE "RX_EAR|RX INT0" | head
'
echo AUDIO_PLAYBACK_ROUTES_DONE
