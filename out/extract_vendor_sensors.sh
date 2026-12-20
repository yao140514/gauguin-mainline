#!/bin/bash
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
DST=/home/yao14/gauguin/tmp/vendor-extract
rm -rf "$DST"; mkdir -p "$DST/etc" "$DST/acdb"
echo "=== rdump /etc/sensors ==="
debugfs -R "rdump /etc/sensors $DST/etc" "$IMG" 2>&1 | tail -2
debugfs -R "rdump /etc/acdbdata $DST/acdb" "$IMG" 2>&1 | tail -2
find "$DST" -maxdepth 4 | head -20
du -sh "$DST/etc/sensors" "$DST/acdb" 2>/dev/null
echo "=== hals.conf ==="
cat "$DST/etc/sensors/hals.conf"
echo "=== sns_reg_config ==="
cat "$DST/etc/sensors/sns_reg_config"
echo "=== judge_calibrated.json ==="
cat "$DST/etc/sensors/judge_calibrated.json"
echo "=== icm4x6xx_0.json ==="
cat "$DST/etc/sensors/config/icm4x6xx_0.json"
echo "=== adux1050_pollux.json ==="
cat "$DST/etc/sensors/config/adux1050_pollux.json"
echo "=== ak991x_dri_0.json ==="
cat "$DST/etc/sensors/config/ak991x_dri_0.json"
echo "=== bu27030_0.json ==="
cat "$DST/etc/sensors/config/bu27030_0.json"
echo "=== 检查 vendor 里的 dsp 目录 ==="
for d in /dsp /lib64 /odm /odm_dlkm /firmware /firmware_mnt; do
  echo "--- $d ---"
  debugfs -R "ls -l $d" "$IMG" 2>/dev/null | grep -iE "sensor|adsp|dsp|hexagon" | head -15
done
echo EXTRACT_SENSORS_DONE
