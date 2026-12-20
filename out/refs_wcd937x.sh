#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== wcd937x.c 260-340 ==="
sed -n '260,340p' $K/sound/soc/codecs/wcd937x.c
echo "=== wcd937x.c 380-414 (hphl_dac_event tail) ==="
sed -n '380,414p' $K/sound/soc/codecs/wcd937x.c
echo "=== wcd937x.c 440-483 (hphr_dac_event tail) ==="
sed -n '440,483p' $K/sound/soc/codecs/wcd937x.c
echo "=== grep hph_mode assignments / ctrl->mode ==="
grep -n "hph_mode\b" $K/sound/soc/codecs/wcd937x.c | head -40
echo "=== clsh ctrl alloc / version ==="
grep -n "wcd_clsh_ctrl_alloc\|codec_version\|WCD937X" $K/sound/soc/codecs/wcd937x.c | head -20
echo REFS_WCD937X_DONE
