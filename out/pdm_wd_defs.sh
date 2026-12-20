#!/bin/sh
H=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.h
VH=/home/yao14/gauguin/src/techpack/audio/asoc/codecs/wcd937x/wcd937x-registers.h
echo "############ mainline PDM_WD 定义 ############"
grep -n "PDM_WD\|EAR_EAR_EN_REG\|EAR_PATH_CTL" -B2 -A6 $H | head -60
echo
echo "############ vendor PDM_WD 定义/注释 ############"
grep -rn "PDM_WD_CTL0\|EAR_EAR_EN_REG" $VH /home/yao14/gauguin/src/techpack/audio/asoc/codecs/wcd937x/wcd937x.c | head -20
