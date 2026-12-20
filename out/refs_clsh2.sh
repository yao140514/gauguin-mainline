#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== wcd-clsh-v2.c 777-875 (_wcd_clsh_ctrl_set_state) ==="
sed -n '777,875p' $K/sound/soc/codecs/wcd-clsh-v2.c
echo "=== wcd-clsh-v2.c 626-716 (v3_state_hph_l) ==="
sed -n '626,716p' $K/sound/soc/codecs/wcd-clsh-v2.c
echo "=== wcd937x.c event functions ==="
grep -nE "static int [a-z0-9_]+_event\(struct snd_soc_dapm_widget" $K/sound/soc/codecs/wcd937x.c
echo "=== wcd937x.c WCD937X_HPH_NEW_INT_RDAC_HD2_CTL_L writes ==="
grep -n "HPH_NEW_INT_RDAC_HD2_CTL" $K/sound/soc/codecs/wcd937x.c
echo REFS_CLSH2_DONE
