#!/bin/bash
OUT=/tmp/vendor_survey
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
echo "=== fp HAL /dev nodes ==="
for f in fp_goodix.so fp_fpc.so fp_service; do
  echo "--- $f"
  strings -n 4 "$OUT/$f" | grep -E '^/dev/|spidev|/sys/|/proc/' | sort -u | head -30
done
echo "=== goodix libgoodixhwfingerprint ==="
debugfs -R "dump /lib64/libgoodixhwfingerprint.so $OUT/libgoodixhwfingerprint.so" "$IMG" >/dev/null 2>&1
strings -n 4 "$OUT/libgoodixhwfingerprint.so" | grep -E '^/dev/|/sys/|/proc/|persist|tee|qsee|gf_|goodix|SPI|spi' | sort -u | head -40
echo "=== fp service pick fpc/goodix ==="
strings -n 3 "$OUT/fp_service" | grep -iE 'fpc|goodix|sensor_modules|sensor_type|fp\.vendor|fingerprint' | sort -u | head -40
echo "=== fpc driver node name / ioctl ==="
grep -n -E 'DEV_NAME|misc_register|device_create|class_create|unlocked_ioctl|copy_from_user|compatible|of_|gpio|platform_driver|spi' /home/yao14/gauguin/los24/drivers/misc/fpr_FingerprintCard/fpc1020_platform_tee.c | head -70
echo "=== spidev in vendor dts ==="
grep -rn 'spidev' /home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom/ 2>/dev/null | head -30
echo "=== qupv3 dtsi spi nodes ==="
grep -n -E 'spi[0-9]+:|se[0-9]+_spi' /home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom/lagoon-qupv3.dtsi 2>/dev/null | head -40
echo "=== gauguin-sm6350.dts ==="
cat /home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom/gauguin-sm6350.dts | head -60
echo "=== overlay dts ==="
grep -n -iE 'spi|i2c|finger|goodix|fpc|nfc|nq' /home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom/gauguin-sm6350-overlay.dts | head -40
echo "=== mainline i2c8 + pinctrl ==="
sed -n '1061,1080p' /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm6350.dtsi
grep -n -A18 'qup_i2c8_default' /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm6350.dtsi | head -40
echo "=== vendor se8 i2c pinctrl ==="
sed -n '523,560p' /home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom/lagoon-pinctrl.dtsi
echo "=== done ==="
