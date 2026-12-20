#!/bin/bash
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
OUT=/tmp/vendor_cam_so
mkdir -p "$OUT"
for f in \
  com.qti.sensor.gauguin_ov8856.so \
  com.qti.sensor.gauguin_ov16a1q.so \
  com.qti.sensor.gauguin_ov02b1b.so \
  com.qti.sensor.gauguin_hi259.so \
  com.qti.sensor.gauguin_s5khm2.so \
  com.qti.sensor.gauguin_imx682.so \
  com.qti.eeprom.gauguin_ov8856_sunny_gt24p64e.so \
  com.qti.eeprom.gauguin_ov02b1b_sunny.so \
  com.qti.eeprom.gauguin_s5khm2_sunny_gt24p128e.so ; do
  debugfs -R "dump /lib64/camera/$f $OUT/$f" "$IMG" >/dev/null 2>&1
done
for f in "$OUT"/*.so; do
  echo "=== $(basename "$f") ==="
  strings "$f" | head -40
done
echo "=== sensor modules bin head strings ==="
for b in com.qti.sensormodule.sunny_ov8856.bin com.qti.sensormodule.sunny_ov02b1b.bin com.qti.sensormodule.sunny_hi259.bin com.qti.sensormodule.sunny_ov16a1q.bin com.qti.sensormodule.sunny_s5khm2.bin; do
  debugfs -R "dump /lib64/camera/$b /tmp/$b" "$IMG" >/dev/null 2>&1
  echo "--- $b ---"
  strings /tmp/$b | grep -iE 'gauguin|sunny|ofilm|ov|hi|s5k|imx|40|48|90|0x' | head -15
done
