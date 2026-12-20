#!/bin/sh
V=/home/yao14/gauguin/src/techpack/audio/asoc/codecs/wcd937x/wcd937x.c
M=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c

echo "########## VENDOR: EAR PA 使能 ##########"
awk '/static void wcd937x_enable_ear_pa/,/^}/' $V

echo "########## VENDOR: RX1/RX2 使能 ##########"
awk '/static void wcd937x_enable_rx1|static void wcd937x_enable_rx2|static void wcd937x_enable_rx3/,/^}/' $V

echo "########## VENDOR: RX supplies 相关写 ##########"
grep -n "RX_SUPPLIES\|RX_BIAS\|ANA_RX" $V | head -20

echo "########## MAINLINE: ear_pa 事件 ##########"
awk '/static int wcd937x_codec_enable_ear_pa/,/^}/' $M

echo "########## MAINLINE: RX 供电相关 ##########"
grep -n "ANA_RX\|RX_SUPPLIES\|RX_BIAS\|ANA_EAR\b" $M | head -20
