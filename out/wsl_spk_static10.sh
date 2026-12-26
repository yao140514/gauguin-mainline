#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== build-gauguin.sh rest ==="; sed -n '80,200p' /home/yao14/gauguin/scripts/build-gauguin.sh
echo "=== scripts dir ==="; ls -la /home/yao14/gauguin/scripts/ | head -30
echo "=== patches dir recent ==="; ls -lt /home/yao14/gauguin/patches/ | head -30
echo "=== i2c7 pinctrl in sm6350 ==="; grep -n -B2 -A14 "qup_i2c7_default\|qup_i2c7_data\|qup_i2c7_scl" $K/arch/arm64/boot/dts/qcom/sm6350.dtsi $K/arch/arm64/boot/dts/qcom/sm6350.dtsi 2>/dev/null | head -60
echo "=== sm6350 sm6350 pinctrl file? ==="; grep -n "i2c7" $K/arch/arm64/boot/dts/qcom/sm6350.dtsi | head; grep -rn "qup_i2c7" $K/arch/arm64/boot/dts/qcom/sm6350*.dtsi | head
echo "=== vendor i2c7 pin refs ==="; grep -rn "qupv3_se7_i2c" /home/yao14/gauguin/tmp/lagoon-pinctrl.dtsi /home/yao14/gauguin/ack/android_kernel_xiaomi_gauguin-lineage-24.0/arch/arm64/boot/dts/vendor/qcom/gauguin-pinctrl.dtsi 2>/dev/null | head -10
echo "=== sm7225 dts tail (i2c10/aw8624 region) ==="; grep -n -B3 -A25 "&i2c10" $K/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts | head -50
echo "=== .config diff to saved? ==="; ls -la $K/.config $K/arch/arm64/configs/* 2>/dev/null | head -10
echo "=== done ==="
