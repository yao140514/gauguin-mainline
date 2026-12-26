#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
A=/home/yao14/gauguin/ack/android_kernel_xiaomi_gauguin-lineage-24.0
echo "=== build script compile part ==="; sed -n '200,420p' /home/yao14/gauguin/scripts/build-gauguin.sh
echo "=== ack qupv3_se7 refs ==="; grep -rn "qupv3_se7_i2c" $A/arch/arm64/boot/dts/vendor/qcom/*.dtsi $A/arch/arm64/boot/dts/vendor/qcom/*.dts 2>/dev/null | head -10
echo "=== ack se7 pinctrl ==="; grep -rn -B2 -A14 "qupv3_se7_i2c_active\|se7_i2c" $A/arch/arm64/boot/dts/vendor/qcom/lagoon-pinctrl.dtsi $A/arch/arm64/boot/dts/vendor/qcom/gauguin-pinctrl.dtsi 2>/dev/null | head -70
echo "=== config WM_ADSP ==="; grep -n "SND_SOC_WM_ADSP\|SND_SOC_CS35L" $K/.config
echo "=== gauguin dts qupv3_id_1 / i2c10 node ==="; grep -n -B2 -A12 "qupv3_id_1\|i2c10" $K/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts | head -50
echo "=== done ==="
