#!/bin/bash
F=/home/yao14/gauguin/tmp/vendor-extract/etc/sensors/config/sm6350_icm4x6xx_0.json
echo "=== orient 段 ==="
sed -n '50,110p' $F
echo "=== placement 段 ==="
sed -n '195,260p' $F
echo "=== registry orient 文件（hexdump） ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
B=/usr/share/qcom/sm7225/Xiaomi/gauguin/sensors/registry
for f in $B/icm4x6xx_0_platform.orient $B/icm4x6xx_0_platform.placement; do
  echo "--- $f ($(stat -c %s $f) bytes)"
  od -An -tx1 -v "$f" | head -6
  echo "as text:"; cat "$f" | tr -c "[:print:]\n" "." | head -5
done
'
echo SENSOR_ORIENT_VALUES_DONE
