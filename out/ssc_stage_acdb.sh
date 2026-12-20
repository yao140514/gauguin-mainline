#!/bin/bash
set -e
cd /home/yao14/gauguin/tmp
echo "=== vendor-extract 结构 ==="
ls vendor-extract; ls vendor-extract/acdb; ls vendor-extract/acdb/acdbdata | head -5
echo "=== 重新打包 acdb ==="
tar czf acdbdata.tar.gz -C vendor-extract/acdb/acdbdata .
ls -la acdbdata.tar.gz; tar tzf acdbdata.tar.gz | head -5
scp -o ConnectTimeout=10 acdbdata.tar.gz root@192.168.0.56:/root/acdbdata.tar.gz
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
BASE=/usr/share/qcom/sm7225/Xiaomi/gauguin
tar xzf /root/acdbdata.tar.gz -C $BASE/acdb && echo ACDB_OK
ls $BASE/acdb | head -8
echo "sns_reg.conf:"; ls -la $BASE/sensors/sns_reg.conf 2>&1
echo "sensors tree:"; find $BASE/sensors -maxdepth 2 | head -10
rm -f /root/acdbdata.tar.gz
'
echo STAGE_ACDB_DONE
