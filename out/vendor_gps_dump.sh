#!/bin/bash
# 从 vendor 镜像提取 GNSS 配置（WSL 侧，只读）
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
OUT=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
for f in /etc/gps.conf /etc/gnss_antenna_info.conf /etc/izat.conf /etc/init/android.hardware.gnss@2.1-service-qti.rc; do
  base=$(basename "$f")
  debugfs -R "dump $f $OUT/vendor_$base" "$IMG" 2>/dev/null
done
ls -l $OUT/vendor_*
echo "=== rc ==="
cat "$OUT/vendor_android.hardware.gnss@2.1-service-qti.rc" 2>/dev/null
echo "=== gps.conf (filtered) ==="
grep -vE '^\s*#|^\s*$' "$OUT/vendor_gps.conf" 2>/dev/null | head -60
echo "=== vendor firmware ls ==="
debugfs -R 'ls -l /firmware' "$IMG" 2>/dev/null | head -20
debugfs -R 'ls -l /firmware/image' "$IMG" 2>/dev/null | grep -iE 'gnss|loc|xtra' | head -20
echo "=== vendor lib64 gnss service bin ==="
debugfs -R 'ls -l /bin' "$IMG" 2>/dev/null | grep -iE 'loc_launcher|gnss' 
echo DONE
