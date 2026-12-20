#!/bin/bash
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
OUT=/tmp/vendor_survey
mkdir -p "$OUT"
debugfs -R "dump /etc/init/nfc-service-nxp.rc $OUT/nfc-service-nxp.rc" "$IMG" >/dev/null 2>&1
debugfs -R "dump /etc/init/android.hardware.biometrics.fingerprint-service.xiaomi.rc $OUT/fp-service.rc" "$IMG" >/dev/null 2>&1
debugfs -R "dump /lib64/hw/fingerprint.goodix.default.so $OUT/fp_goodix.so" "$IMG" >/dev/null 2>&1
debugfs -R "dump /lib64/hw/fingerprint.fpc.default.so $OUT/fp_fpc.so" "$IMG" >/dev/null 2>&1
debugfs -R "dump /lib64/libsn100u_fw.so $OUT/libsn100u_fw.so" "$IMG" >/dev/null 2>&1
debugfs -R "dump /lib64/nfc_nci_nxp_snxxx.so $OUT/nfc_nci_nxp_snxxx.so" "$IMG" >/dev/null 2>&1
echo "=== nfc-service-nxp.rc ==="; cat "$OUT/nfc-service-nxp.rc"
echo "=== fp-service.rc ==="; cat "$OUT/fp-service.rc"
echo "=== goodix HAL strings (/dev, sysfs, persist, spi) ==="
strings -n 5 "$OUT/fp_goodix.so" | grep -iE '/dev/|/sys/|/proc/|spi|gpio|goodix|reset|irq|persist|tee|qsee|tz|fp_' | sort -u | head -60
echo "=== fpc HAL strings ==="
strings -n 5 "$OUT/fp_fpc.so" | grep -iE '/dev/|/sys/|/proc/|spi|gpio|fpc|reset|irq|persist|tee|qsee|tz|fpc1020' | sort -u | head -60
echo "=== nfc hal strings (dev/fw) ==="
strings -n 5 "$OUT/nfc_nci_nxp_snxxx.so" | grep -iE '/dev/|sn100|pn5|firmware|fw|gpio|nq-nci|nxp' | sort -u | head -50
echo "=== libsn100u_fw.so info ==="
file "$OUT/libsn100u_fw.so"; strings -n 6 "$OUT/libsn100u_fw.so" | head -30
echo "=== fpc/goodix HAL elf info ==="
file "$OUT/fp_goodix.so" "$OUT/fp_fpc.so"
echo "=== done ==="
