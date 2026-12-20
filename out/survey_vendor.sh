#!/bin/bash
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
OUT=/tmp/vendor_survey
mkdir -p "$OUT"
debugfs -R "dump /build.prop $OUT/build.prop" "$IMG" >/dev/null 2>&1
debugfs -R "dump /etc/vintf/manifest.xml $OUT/manifest.xml" "$IMG" >/dev/null 2>&1
debugfs -R "dump /libnfc-nci.conf $OUT/libnfc-nci.conf" "$IMG" >/dev/null 2>&1
debugfs -R "dump /libnfc-nxp.conf $OUT/libnfc-nxp.conf" "$IMG" >/dev/null 2>&1
debugfs -R "dump /etc/libnfc-nci.conf $OUT/etc_libnfc-nci.conf" "$IMG" >/dev/null 2>&1
debugfs -R "dump /etc/libnfc-nxp.conf $OUT/etc_libnfc-nxp.conf" "$IMG" >/dev/null 2>&1
echo "=== build.prop fp/nfc props ==="
grep -iE 'finger|nfc|hardware|goodix|fpc|model|device' "$OUT/build.prop" | head -40
echo "=== /firmware ==="
debugfs -R "ls -l /firmware" "$IMG" 2>/dev/null | head -60
echo "=== /etc vintf / nfc ==="
debugfs -R "ls -l /etc" "$IMG" 2>/dev/null | grep -iE 'nfc|finger|vintf|goodix|fpc|init' | head -40
echo "=== /etc/vintf ==="
debugfs -R "ls -l /etc/vintf" "$IMG" 2>/dev/null | head -20
echo "=== manifest grep ==="
grep -iE 'finger|nfc|goodix|fpc|nxp' "$OUT/manifest.xml" | head -40
echo "=== nfc conf key lines ==="
grep -nE 'NXP|SN|PN5|FW|TRANSPORT|I2C|GPIO|ADDR|NCI' "$OUT/libnfc-nxp.conf" "$OUT/libnfc-nci.conf" "$OUT/etc_libnfc-nxp.conf" 2>/dev/null | head -50
echo "=== etc init rc grep ==="
for f in $(debugfs -R "ls -l /etc/init" "$IMG" 2>/dev/null | awk '{print $NF}' | grep -iE 'nfc|finger|goodix|fpc'); do echo "  $f"; done
echo "=== lib64/hw full ==="
debugfs -R "ls -l /lib64/hw" "$IMG" 2>/dev/null
echo "=== done ==="
