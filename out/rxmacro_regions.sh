#!/bin/sh
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/lpass-rx-macro.c
echo "############ RX0/RX1 相关寄存器定义 ############"
grep -nE "^#define (CDC_RX_RX0|CDC_RX_RX1|RX0_|RX1_|CDC_RX0|CDC_RX1|CDC_RX_INT0|CDC_RX_INT1|CDC_RX0_)" $F | head -60
echo
echo "############ 播放 dump 中 0x300-0x600 区域 ############"
awk -F: 'NR>=35 && NR<=1031 {a=$1; sub(/^ +/,"",a); if (a ~ /^[0-9a-f]+$/) {v=strtonum("0x" a); if (v>=0x300 && v<=0x600) print}}' /tmp/regmaps_out.txt | head -120
