#!/bin/sh
M=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo "############ set_swr_port / set_compander 被谁使用（控件定义）############"
grep -n "set_swr_port\|set_compander\|HPH_L\|HPH_R\|SWR_PORT\|SOC_SINGLE_EXT\|SOC_ENUM_EXT\|snd_kcontrol_new" $M | sed -n '1,80p'
echo
echo "############ 控件命名附近 2040-2160 ############"
sed -n '2040,2170p' $M
