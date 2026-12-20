#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
BASE=/usr/share/qcom/sm7225/Xiaomi/gauguin
echo "=== socinfo 已复制文件 ==="
for f in $BASE/socinfo/*; do echo "--- $(basename $f):"; head -c 100 "$f"; echo; done
echo "=== 当前 /sys/devices/soc0 ==="
ls /sys/devices/soc0/
for f in hw_platform platform_subtype platform_subtype_id platform_version soc_id revision; do
  echo -n "$f: "; cat /sys/devices/soc0/$f 2>&1 || echo MISSING
done
echo "=== 尝试补充 platform_version ==="
echo "0x00000000" > $BASE/socinfo/platform_version 2>/dev/null || true
ls $BASE/socinfo
echo SOCINFO_CHECK_DONE
'
echo RC=$?
