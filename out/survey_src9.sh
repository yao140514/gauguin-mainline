#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
OUT=/tmp/vendor_survey
echo "=== fp_service HAL selection strings ==="
strings -n 4 "$OUT/fp_service" | grep -iE 'fingerprint\.|\.so|persist|ro\.hardware|sensor_modules|vendor|fpc|goodix' | sort -u | head -60
echo "=== mainline nxp-nci i2c set_mode ==="
sed -n '44,60p' "$K/drivers/nfc/nxp-nci/i2c.c"
echo "=== mainline nxp-nci firmware.c download entry ==="
sed -n '190,235p' "$K/drivers/nfc/nxp-nci/firmware.c"
echo "=== mainline nxp-nci core ops / mode transitions ==="
sed -n '80,135p' "$K/drivers/nfc/nxp-nci/core.c"
echo "=== mainline sm6350 i2c8/clock confirm ==="
grep -n -E 'GCC_QUPV3_WRAP1_S2_CLK|gpi_dma1' "$K/arch/arm64/boot/dts/qcom/sm6350.dtsi" | head -5
echo "=== vendor gauguin dts nq@28 props (no supply/clocks?) ==="
sed -n '932,952p' /home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom/gauguin-sm6350.dtsi
echo "=== done ==="
