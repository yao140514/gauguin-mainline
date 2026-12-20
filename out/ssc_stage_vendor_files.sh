#!/bin/bash
set -e
cd /home/yao14/gauguin/tmp
tar czf ssc-vendor-files.tar.gz -C /home/yao14/gauguin/tmp/vendor-extract/etc sensors -C /home/yao14/gauguin/tmp/vendor-extract acdb/acdbdata
ls -la ssc-vendor-files.tar.gz
scp -o ConnectTimeout=10 ssc-vendor-files.tar.gz root@192.168.0.56:/root/ssc-vendor-files.tar.gz
echo "=== 设备端部署到 /usr/share/qcom/sm7225/Xiaomi/gauguin ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
set -e
BASE=/usr/share/qcom/sm7225/Xiaomi/gauguin
mkdir -p $BASE/sensors/config $BASE/sensors/registry $BASE/acdb $BASE/dsp/adsp $BASE/socinfo
TMP=/tmp/ssc-vendor
rm -rf $TMP; mkdir -p $TMP
tar xzf /root/ssc-vendor-files.tar.gz -C $TMP
# sensors
cp -a $TMP/sensors/config/. $BASE/sensors/config/
cp $TMP/sensors/sns_reg_config $BASE/sensors/sns_reg.conf
# acdb
cp -a $TMP/acdbdata/. $BASE/acdb/
# persist registry
mkdir -p /mnt/probe23
mountpoint -q /mnt/probe23 || mount -o ro /dev/sda23 /mnt/probe23
cp -a /mnt/probe23/sensors/registry/registry/. $BASE/sensors/registry/
umount /mnt/probe23 2>/dev/null || true
# socinfo（从当前 sysfs 复制普通文件）
for f in /sys/devices/soc0/*; do
  [ -f "$f" ] && cp "$f" $BASE/socinfo/ 2>/dev/null || true
done
echo "--- 部署结果 ---"
find $BASE -maxdepth 3 | head -40
echo "config count: $(ls $BASE/sensors/config | wc -l), registry count: $(ls $BASE/sensors/registry | wc -l), socinfo: $(ls $BASE/socinfo | wc -l)"
du -sh $BASE
rm -rf $TMP
'
echo STAGE_DONE
