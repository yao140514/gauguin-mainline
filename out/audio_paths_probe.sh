#!/bin/bash
echo "=== 设备：RX_CODEC routing 名称 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
amixer -c 0 scontrols | grep -iE "RX_CODEC|CODEC_DMA_RX" | head -20
echo "--- EAR_RDAC 状态 ---"
amixer -c 0 cget name=EAR_RDAC 2>&1 | head -5
echo "--- 前 10 个 wcd 相关开关(含 EAR/HPH/RX) ---"
amixer -c 0 contents 2>/dev/null | grep -B1 -A2 -E "name=.EAR_|name=.HPH|name=.RX1|name=.RX2|name=.RX3" | head -40
'
echo "=== WSL：wcd937x DAPM 控件名 ==="
grep -nE "SOC_DAPM_SINGLE|snd_soc_dapm_route" /home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c | grep -iE "EAR|HPH|AUX|RX1|RX2|RX3|SPK" | head -40
echo "=== WSL：vendor mixer_paths 中 ear 相关（提取） ==="
debugfs -R "dump /etc/mixer_paths_lagoonqrd.xml /tmp/mixer_paths_gauguin.xml" /home/yao14/gauguin/tmp/vendor-gauguin.img 2>/dev/null
ls -la /tmp/mixer_paths_gauguin.xml 2>/dev/null
grep -n -i "ear" /tmp/mixer_paths_gauguin.xml 2>/dev/null | head -20
echo AUDIO_PATHS_PROBE_DONE
