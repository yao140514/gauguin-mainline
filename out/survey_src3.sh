#!/bin/bash
OUT=/tmp/vendor_survey
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
echo "=== vendor defconfig ==="
cat /home/yao14/gauguin/los24/arch/arm64/configs/vendor/xiaomi/gauguin.config 2>/dev/null | grep -iE 'FINGER|FPC|GOODIX|NFC|NQ|NXP|SPIDEV|SPI' | head -40
echo "=== dump libs ==="
for p in /lib64/libgf_hal.so /lib64/libgf_ca.so /lib64/libgoodixhwfingerprint.so; do
  n=$(basename $p); debugfs -R "dump $p $OUT/$n" "$IMG" >/dev/null 2>&1
done
echo "=== goodix libs /dev /sys strings ==="
for n in libgf_hal.so libgf_ca.so libgoodixhwfingerprint.so fp_goodix.so; do
  echo "--- $n"
  strings -n 4 "$OUT/$n" 2>/dev/null | grep -E '/dev/|/sys/|spidev|SPI_|GF_|ioctl|goodix_fp|gf_fingerprint|persist\.' | sort -u | head -35
done
echo "=== fpc HAL /dev /sys strings ==="
strings -n 4 "$OUT/fp_fpc.so" 2>/dev/null | grep -E '/dev/|/sys/|spidev|fpc1020|hw_resource|irq|rst|tee_' | sort -u | head -40
echo "=== fpc driver bottom (sysfs / probe) ==="
grep -n -E 'DEVICE_ATTR|attribute_group|sysfs|platform_driver|probe|of_device_id|compatible|name =|request_vreg|irq_node|of_find|of_get' /home/yao14/gauguin/los24/drivers/misc/fpr_FingerprintCard/fpc1020_platform_tee.c | tail -50
echo "=== lagoon.dtsi spi nodes / status ==="
grep -n -E 'spi@|se[0-9]+_spi|qupv3_se[0-9]+_spi|spidev' /home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom/lagoon.dtsi | head -40
echo "=== gauguin-sm6350.dtsi spi lines ==="
grep -n -iE 'spi|spidev' /home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom/gauguin-sm6350.dtsi
echo "=== overlay dts ==="
cat /home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom/gauguin-sm6350-overlay.dts
echo "=== lagoon-qupv3 spi list ==="
grep -n -E 'spi@|i2c@|uart@' /home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom/lagoon-qupv3.dtsi | head -40
echo "=== done ==="
