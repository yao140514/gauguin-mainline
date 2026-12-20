#!/bin/bash
DTS=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom
echo "=== 目录里 pm6350 文件 ==="
ls $DTS | grep -iE "pm6350|sm6350|sm7225"
echo "=== 全 dts 目录中 pm6350 引用 ==="
grep -rn "pm6350" $DTS --include="*.dts*" | head -20
echo "=== sm6350.dtsi 里 spmi 与 pwrkey ==="
grep -n "spmi\|pwrkey\|qpnp-power-on\|pon@" $DTS/sm6350.dtsi | head -30
echo "=== 找含 pm6350 的 dtsi 内的 pon 定义 ==="
F=$(grep -rl "pm6350" $DTS --include="*.dtsi" | head -1)
echo "file=$F"
if [ -n "$F" ]; then grep -n "pon\|pwrkey\|resin\|compatible" $F | head -30; fi
echo FIND_PM6350_DONE
