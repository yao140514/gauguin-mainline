#!/bin/sh
M=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo "############ mainline: RX_EAR Mode / EAR 相关控件与 widget ############"
grep -n 'RX_EAR\|"EAR\|EAR_\|ear_' $M | head -60
echo
echo "############ mainline: DAPM widget 表 ############"
sed -n '2230,2330p' $M
