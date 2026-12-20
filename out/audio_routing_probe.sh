#!/bin/bash
echo "=== 设备：含 CODEC 的所有 scontrols ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'amixer -c 0 scontrols | grep -i "CODEC" | head -60; echo ---; amixer -c 0 scontrols | grep -ciE "RX_CODEC|CODEC_DMA_RX"'
echo "=== WSL: q6routing 命名模板 ==="
grep -n "Audio Mixer\|Mixer %s\|mixer" /home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6routing.c | head -25
echo "=== WSL: vendor 镜像中的音频配置文件名 ==="
debugfs -R "ls -l /etc" /home/yao14/gauguin/tmp/vendor-gauguin.img 2>/dev/null | grep -iE "mixer|audio|snd|acdb" | head -20
echo AUDIO_ROUTING_PROBE_DONE
