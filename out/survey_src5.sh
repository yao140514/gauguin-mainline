#!/bin/bash
echo "=== src tree ==="
ls /home/yao14/gauguin/src/arch/arm64/boot/dts/qcom 2>/dev/null | grep -iE 'gauguin|sm7225|sm6350' | head
ls /home/yao14/gauguin/src | head -40
echo "=== src gauguin dts fp/nfc grep ==="
grep -rn -iE 'finger|goodix|fpc|nfc|nq@' /home/yao14/gauguin/src/arch/arm64/boot/dts/vendor/qcom/gauguin* 2>/dev/null | head -20
echo "=== mainline gauguin gpio usage ==="
grep -n -E 'tlmm [0-9]+|gpios =|pins = "gpio(6|7|8|9|17|18|19|20)"|gpio6|gpio7|gpio8|gpio9|gpio17|gpio18|gpio19|gpio20' /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts | head -60
echo "=== mainline pm6350 l8 ==="
grep -n -E 'pm6350_l8|regulator-name|ldo8|L8' /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/pm6350.dtsi | head -20
grep -n -E 'pm6350' /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts | head -20
echo "=== mainline tlmm gpio count sm6350 pinctrl ==="
grep -n -E 'ngpios|gpio-ranges|sm6350-tlmm|compatible' /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm6350.dtsi | grep -iE 'tlmm|pinctrl' | head -10
grep -n -B2 -A10 'tlmm: pinctrl' /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm6350.dtsi | head -30
echo "=== mainline qup_i2c8 and spi in gauguin ==="
sed -n '375,470p' /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "=== done ==="
