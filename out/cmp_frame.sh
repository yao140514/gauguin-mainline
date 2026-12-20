#!/bin/sh
G=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
S=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm8250.dtsi
Q=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c

echo "=== 我们的 DTS: swr1/swr2 的 帧/默认参数 ==="
grep -n "default-row\|default-col\|swr-num-ports\|swr-num-dev\|preserve-clock" $G
echo
echo "=== sm8250.dtsi swr1 参考 (2670-2760) ==="
sed -n '2670,2760p' $S
echo
echo "=== mainline qcom.c 里 rows/cols 默认与 FRAME_CTRL 计算 ==="
grep -n "default-row\|default-col\|rows_index\|cols_index\|FRAME_CTRL" $Q | head -20
