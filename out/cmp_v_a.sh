#!/bin/sh
V=/home/yao14/gauguin/src/techpack/audio/asoc/codecs/wcd937x/wcd937x.c
M=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo "########## VENDOR 340-420 (RX_SUPPLIES 开关上下文) ##########"
sed -n '340,420p' $V
echo
echo "########## VENDOR 440-500 (EAR PA + HPH LOWPOWER) ##########"
sed -n '440,500p' $V
