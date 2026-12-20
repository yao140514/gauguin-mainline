#!/bin/bash
for b in com.qti.sensormodule.sunny_ov8856.bin com.qti.sensormodule.sunny_ov02b1b.bin com.qti.sensormodule.sunny_hi259.bin com.qti.sensormodule.sunny_ov16a1q.bin com.qti.sensormodule.sunny_s5khm2.bin com.qti.sensormodule.sunny_imx682.bin; do
  echo "--- $b ---"
  strings "/tmp/$b" 2>/dev/null | grep -aiE 'gauguin|sunny|ofilm|ov[0-9]|hi[0-9]|s5k|imx|wide|macro|depth|ultra|front' | head -12
done
echo "=== los24 sensor driver search ==="
grep -rl 's5khm2\|ov8856\|hi259\|ov02b1b\|ov16a1q' /home/yao14/gauguin/los24/techpack/camera --include=*.c 2>/dev/null | head
echo "=== cam_cust ==="
ls /home/yao14/gauguin/los24/techpack/camera/drivers/cam_cust/ 2>/dev/null
echo "=== techpack/camera files count ==="
find /home/yao14/gauguin/los24/techpack/camera -name '*.c' | wc -l
echo "=== search all gauguin for ov8856 c files ==="
find /home/yao14/gauguin -maxdepth 6 -type f \( -iname '*ov8856*' -o -iname '*hi259*' -o -iname '*ov02b1b*' \) 2>/dev/null | head -20
