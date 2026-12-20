#!/bin/bash
echo "=== WSL: wcd937x-sdw DAPM/AIF ==="
grep -n "AIF\|dapm\|DAI\|stream_name" /home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x-sdw.c | head -30
echo "=== WSL: wcd937x.c DAI stream ==="
grep -n "stream_name\|wcd937x_dai_ops\|snd_soc_dai_driver" /home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c | head -20
echo "=== 设备: debugfs asoc ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
ls /sys/kernel/debug/asoc 2>/dev/null
ls /sys/kernel/debug/asoc/*/dapm 2>/dev/null | head -20
echo "--- card dai list ---"
ls /sys/kernel/debug/asoc/*/ 2>/dev/null | head -20
'
echo WCD_AIF_DAPM_CHECK_DONE
