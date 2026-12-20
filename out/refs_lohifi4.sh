#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== vendor xml 3634-3652 ==="
sed -n '3634,3652p' /home/yao14/gauguin/tmp/mixer_paths_lagoonqrd.xml
echo "=== wcd937x.h selected defs ==="
grep -nE "WCD937X_ANA_RX_SUPPLIES|WCD937X_ANA_HPH\b|WCD937X_DIGITAL_CDC_DIG_CLK_CTL|WCD937X_DIGITAL_CDC_ANA_CLK_CTL|WCD937X_HPH_L_EN|WCD937X_HPH_R_EN|WCD937X_HPH_RDAC_CLK_CTL1|WCD937X_HPH_NEW_INT_RDAC_HD2_CTL_L|WCD937X_DIGITAL_PDM_WD_CTL0|WCD937X_DIGITAL_INTR_MASK_1|WCD937X_DIGITAL_INTR_STATUS_1" $K/sound/soc/codecs/wcd937x.h | head -30
echo "=== 0x3009 ANA_HPH bits in wcd937x.h ==="
grep -n "ANA_HPH" $K/sound/soc/codecs/wcd937x.h | head -20
echo "=== HPH_L_EN bits ==="
grep -n "HPH_L_EN\|HPH_R_EN" $K/sound/soc/codecs/wcd937x.h | head -20
echo "=== rxmacro 0x408/0x488 path ctl bits ==="
grep -n "RX_PATH_CTL\|HPH_LOHIFI\|HPH_ULP\|RX0_PATH\|RX1_PATH" $K/sound/soc/codecs/lpass-rx-macro.c | head -30
echo REFS_LOHIFI4_DONE
