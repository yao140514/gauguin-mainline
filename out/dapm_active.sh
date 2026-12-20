#!/bin/sh
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/soc-dapm.c
echo "############ 'stream %s %s' 打印处 ############"
grep -n 'inactive\|active"' $F | head -20
echo
echo "############ w->active 赋值/使用处 ############"
grep -n 'w->active\|->active =' $F | head -40
