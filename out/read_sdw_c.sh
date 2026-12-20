#!/bin/sh
L=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom
echo "############ sdw.c ############"
sed -n '1,220p' $L/sdw.c 2>/dev/null
