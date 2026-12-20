#!/bin/sh
L=/home/yao14/gauguin/linux-7.3.7
F=$L/sound/soc/qcom/sm8250.c
echo "############ sm8250.c 全文（前 260 行）############"
sed -n '1,260p' $F
