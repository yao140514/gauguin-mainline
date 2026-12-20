#!/bin/bash
D=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm6350.dtsi
echo "=== timer ==="
grep -n "timer" $D | head -12
echo "=== chosen/stdout ==="
grep -n "stdout-path\|chosen" $D | head -8
grep -n "serial@" $D | head -12
echo "=== imem/tcsr/qfprom/spmi/regulators ==="
grep -n "imem@\|tcsr@\|qfprom@\|spmi@\|0x146\|0x1f\|0x784000" $D | head -20
echo "=== memory node ==="
grep -n "memory@\|reserved-memory" $D | head -30
echo "=== pmic ==="
grep -n "spmi_bus\|pm6350\|pm6150\|pm7250" $D | head -20
echo SM6350_LOOK_DONE
