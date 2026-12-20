#!/bin/sh
M=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo "########## mainline 290-345 (ANA_RX_SUPPLIES 开关所在函数) ##########"
sed -n '290,345p' $M
echo
echo "########## mainline: ear_dac / hphl_dac / hphl_pa 三个事件函数 ##########"
grep -n "^static int wcd937x_codec_.*_event\|^static int wcd937x_codec_enable_.*_pa" $M
