#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== q6v5_pas 里 auto_boot 相关 ==="
grep -n "auto_boot\|rproc_boot\|firmware-name\|firmware_name" drivers/remoteproc/qcom_q6v5_pas.c | head -20
echo "=== remoteproc core auto_boot ==="
grep -rn "auto_boot" drivers/remoteproc/remoteproc_core.c drivers/remoteproc/remoteproc_sysfs.c 2>/dev/null | head -20
echo "=== 设备树里有没有 auto-boot 属性 ==="
grep -rn "auto-boot\|auto_boot" arch/arm64/boot/dts/qcom/sm6350.dtsi arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts arch/arm64/boot/dts/qcom/sm7225-fairphone-fp4.dts 2>/dev/null | head
echo "=== 看 mpss 节点完整定义（sm6350.dtsi 1698 起）==="
sed -n '1698,1745p' arch/arm64/boot/dts/qcom/sm6350.dtsi
echo Q6V5_DONE
