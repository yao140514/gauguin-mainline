#!/bin/sh
H=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.h
echo "=== 0x3000~0x3010 寄存器定义 ==="
grep -nE "define WCD937X_ANA_[A-Z0-9_]+\s+0x30(0[0-9a-f]|1[0-9a-f])" $H | head -30
echo
echo "=== EAR / HPH / RX_SUPPLIES / BIAS 定义 ==="
grep -nE "define WCD937X_(ANA_EAR|ANA_HPH|ANA_RX_SUPPLIES|ANA_BIAS|BIAS_VBG|RX_BIAS|FLYBACK_EN|HPH_L_EN|HPH_R_EN)\b" $H
echo
echo "=== DIGITAL CDC 0x3400 段关键 ==="
grep -nE "define WCD937X_DIGITAL_(CDC_RX0_CTL|CDC_RX1_CTL|CDC_RX2_CTL|CDC_EAR_PATH_CTL|CDC_RX0_PATH_CTL|PDM_WD_CTL0|EFUSE_REG_16)\b" $H
