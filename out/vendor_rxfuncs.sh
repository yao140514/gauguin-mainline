#!/bin/sh
V=/home/yao14/gauguin/src/techpack/audio/asoc/codecs/wcd937x/wcd937x.c
echo "############ vendor wcd937x.c 全部函数名（筛选 rx/ear/hph/pa/clk/path）############"
grep -nE "^(static )?(int|void|bool|u8|u16|u32) wcd937x[a-z0-9_]*\(" $V | grep -iE "rx|ear|hph|pa|clk|path|enable|disable|pg|bias|dsm" | head -60
echo
echo "############ vendor: 任何写 ANA_RX_SUPPLIES / ANA_EAR / ANA_HPH 的位置 ############"
grep -n "WCD937X_ANA_RX_SUPPLIES\|WCD937X_ANA_EAR\b\|WCD937X_ANA_HPH\b\|WCD937X_ANA_EAR_COMPANDER_CTL" $V | head -30
