#!/bin/sh
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/lpass-rx-macro.c
echo "############ 关键寄存器定义（前 80 个 define 含 RX）############"
grep -nE "^#define (CDC_RX|CDC_RX0|CDC_RX1|CDC_RX2|CDC_RX3|CDC_DEM|CDC_INT|RX_)" $F | head -80
echo
echo "############ DAPM 里 rx 路径的寄存器位 / 事件 ############"
grep -n "SND_SOC_DAPM.*RX_RX0\|SND_SOC_DAPM.*RX0\|RX0_MUX\|DEM\|MIX1\|INTERP" $F | head -60
