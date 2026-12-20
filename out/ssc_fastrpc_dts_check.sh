#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== sm6350.dtsi 中 fastrpc ==="
grep -n "fastrpc" arch/arm64/boot/dts/qcom/sm6350.dtsi | head -10
echo "=== fastrpc.c 中 compatible 列表 ==="
grep -n "compatible\|.name = \|sm6350\|sm7225\|sm8250\|sdm845" drivers/misc/fastrpc.c | head -40
echo "=== 其它 SoC dtsi 的 fastrpc 节点示例（sm8250）==="
grep -n -A12 "fastrpc" arch/arm64/boot/dts/qcom/sm8250.dtsi | head -30
echo "=== drivers/misc/fastrpc.c 开头注释/版本 ==="
head -30 drivers/misc/fastrpc.c
echo FASTRPC_DTS_DONE
