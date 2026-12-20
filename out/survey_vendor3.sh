#!/bin/bash
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
OUT=/tmp/vendor_survey
mkdir -p "$OUT"
echo "=== dump fp_service ==="
debugfs -R "dump /bin/hw/android.hardware.biometrics.fingerprint-service.xiaomi $OUT/fp_service" "$IMG" >/dev/null 2>&1
ls -l "$OUT/fp_service"
echo "--- fp_service strings ---"
strings -n 4 "$OUT/fp_service" | grep -iE 'fpc|goodix|finger|sensor|persist|prop|lib.*so|/dev/|/sys/' | sort -u | head -60
echo "=== lib64 fingerprint-related libs ==="
debugfs -R "ls -l /lib64" "$IMG" 2>/dev/null | grep -iE 'gf_|goodix|fpc|fingerprint|nfc|nxp|sn100|ese|qsee|tee|tz' 
echo "=== etc/init/hw rc grep ==="
for f in $(debugfs -R "ls -l /etc/init/hw" "$IMG" 2>/dev/null | awk '{print $NF}' | grep -E '\.rc$'); do
  hit=$(debugfs -R "dump /etc/init/hw/$f /tmp/_rc_tmp" "$IMG" >/dev/null 2>&1; grep -iE 'spidev|goodix|fpc|finger|nq-nci|nfc|/dev/spi' /tmp/_rc_tmp)
  if [ -n "$hit" ]; then echo "--- $f"; echo "$hit"; fi
done
echo "=== /dev nodes in init rc ==="
debugfs -R "dump /etc/init/hw/init.qcom.rc /tmp/_init_qcom_rc" "$IMG" >/dev/null 2>&1
grep -n -iE 'spi|finger|goodix|fpc|nfc|nq' /tmp/_init_qcom_rc | head -40
echo "=== /vendor/etc/init other ==="
debugfs -R "ls -l /etc/init" "$IMG" 2>/dev/null | awk '{print $NF}' | tr '\n' ' '; echo
echo "=== mainline config relevant ==="
grep -E 'CONFIG_NFC|CONFIG_GNSS|CONFIG_I2C_QCOM_GENI|CONFIG_SPI_QCOM_GENI|CONFIG_PINCTRL_SM6350|CONFIG_GPIOLIB|CONFIG_LIBFPRINT|CONFIG_CRYPTO' /home/yao14/gauguin/linux-7.3.7/.config | head -30
echo "=== vendor defconfig location ==="
find /home/yao14/gauguin/los24/arch/arm64/configs -iname '*gauguin*' -o -iname '*lagoon*' -o -iname '*sm6350*' 2>/dev/null | head
echo "=== done ==="
