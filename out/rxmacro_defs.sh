#!/bin/sh
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/lpass-rx-macro.c
echo "############ RX0 PATH CTL 位域定义 150-230 ############"
sed -n '150,230p' $F
echo
echo "############ Digital Volume 控件定义 ############"
grep -n "Digital Volume" $F | head -20
echo
echo "############ VOL_CTL 相关宏 ############"
grep -n "RX_VOL_CTL\|RX_VOL_MIX_CTL\|DIGITAL_VOL\|VOL_CTL_MASK" $F | head -30
