#!/bin/bash
echo "=== vendor mixer_paths: ear 路径块 ==="
sed -n '3420,3485p' /tmp/mixer_paths_gauguin.xml
echo "=== vendor mixer_paths: speaker / headphones 路径名 ==="
grep -nE '<path name="[^"]*(speaker|headphone|headset|ear|voice)' /tmp/mixer_paths_gauguin.xml | head -20
echo "=== wcd937x 驱动文件 ==="
ls /home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/ | grep -i wcd937
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
grep -nE "EAR_RDAC|EAR PA|RX_EAR|HPHL_RDAC|CLSH PA|EAR_SPKR" "$F" | head -30
echo AUDIO_WCD_READ_DONE
