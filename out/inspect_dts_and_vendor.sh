#!/bin/sh
L=/home/yao14/gauguin/linux-7.3.7
G=$L/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "############ mainline qcom.c 里 div2 / clk 切换 ############"
grep -rn "div2\|SWRM_CTRL\b\|clk_switch\|swrm_clk" $L/drivers/soundwire/qcom.c | head -20
echo
echo "############ 我们的 DTS: rxmacro / swr1 ############"
awk '/rxmacro: rxmacro@3200000|rxmacro@3200000/{f=1} f{print} /txmacro@3220000/{exit}' $G | head -80
echo
echo "############ 我们的 DTS: swr1 body ############"
sed -n '/swr1: soundwire@3210000/,/};/p' $G
echo
echo "############ vendor: swrm_get_port_config / si 计算 ############"
grep -n "si =\|->si\b\|sample_interval\|SWR_MAX_COL\|port_mapping" /home/yao14/gauguin/src/techpack/audio/soc/swr-mstr-ctrl.c | head -40
