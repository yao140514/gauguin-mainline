#!/bin/sh
L=/home/yao14/gauguin/linux-7.3.7
V=/home/yao14/gauguin/src/techpack/audio
echo "############ mainline: CLSH PA Switch / wcd_clsh ############"
grep -rn "CLSH PA Switch\|wcd_clsh_ctrl_set_state\|clsh_ctrl" $L/sound/soc/codecs/*.c $L/sound/soc/codecs/*.h 2>/dev/null | head -20
echo
echo "############ 有没有单独的 wcd-clsh 文件 ############"
ls $L/sound/soc/codecs/ | grep -i "clsh\|wcd937"
echo
echo "############ mainline wcd937x.c 里 CLSH / class-h 相关代码 ############"
grep -n -i "clsh" $L/sound/soc/codecs/wcd937x.c | head -40
