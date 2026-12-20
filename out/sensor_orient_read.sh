#!/bin/bash
echo "=== sm6350_icm4x6xx_0.json orient/mount 相关 ==="
grep -n -i "orient\|matrix\|mount\|placement" /home/yao14/gauguin/tmp/vendor-extract/etc/sensors/config/sm6350_icm4x6xx_0.json | head -20
echo "=== icm4x6xx_0.json ==="
grep -n -i "orient\|matrix\|mount" /home/yao14/gauguin/tmp/vendor-extract/etc/sensors/config/icm4x6xx_0.json | head
echo "=== 设备 registry 中 orient 文件 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
B=/usr/share/qcom/sm7225/Xiaomi/gauguin/sensors/registry
ls $B | grep -iE "orient|place|matrix" | head -10
for f in $B/*orient* $B/*placement*; do [ -f "$f" ] && { echo "--- $f"; xxd "$f" | head -5; }; done
'
echo SENSOR_ORIENT_READ_DONE
