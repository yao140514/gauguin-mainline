#!/bin/sh
M=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo "########## mainline hphl_dac_event 337-412 ##########"
sed -n '337,412p' $M
echo
echo "########## mainline ear_dac_event 481-536 ##########"
sed -n '481,536p' $M
