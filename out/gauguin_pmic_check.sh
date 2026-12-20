#!/bin/bash
DTS=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom
echo "=== gauguin.dts 头部 40 行 ==="
head -40 $DTS/sm7225-xiaomi-gauguin.dts
echo "=== gauguin.dts pmic@0 / pon / pwrkey / gpio / 音量 ==="
grep -n "pmic@0\|pmic@2\|pon@\|pwrkey\|resin\|pm6350\|GPIO_ACTIVE\|gpio-keys" $DTS/sm7225-xiaomi-gauguin.dts | head -30
echo "=== pm6350.dtsi 全文（1-110 行）==="
sed -n '1,110p' $DTS/pm6350.dtsi
echo "=== Sony 机型 gpio-keys（30-55 行）==="
sed -n '30,55p' $DTS/sm6350-sony-xperia-lena-pdx213.dts
echo GAUGUIN_PMIC_DONE
