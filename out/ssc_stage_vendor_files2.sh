#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
BASE=/usr/share/qcom/sm7225/Xiaomi/gauguin
mkdir -p $BASE/sensors/config $BASE/sensors/registry $BASE/acdb $BASE/dsp/adsp $BASE/socinfo
TMP=/tmp/ssc-vendor
rm -rf $TMP; mkdir -p $TMP
echo "--- tar ---"
tar xzf /root/ssc-vendor-files.tar.gz -C $TMP; echo "tar rc=$?"
ls $TMP; ls $TMP/sensors | head
echo "--- copy config ---"
cp -a $TMP/sensors/config/. $BASE/sensors/config/; echo "rc=$?"
cp $TMP/sensors/sns_reg_config $BASE/sensors/sns_reg.conf; echo "rc=$?"
echo "--- copy acdb ---"
cp -a $TMP/acdbdata/. $BASE/acdb/; echo "rc=$?"
echo "--- persist ---"
mkdir -p /mnt/probe23
mountpoint -q /mnt/probe23 || mount -o ro /dev/sda23 /mnt/probe23; echo "mount rc=$?"
cp -a /mnt/probe23/sensors/registry/registry/. $BASE/sensors/registry/; echo "cp registry rc=$?"
umount /mnt/probe23 2>/dev/null
echo "--- socinfo ---"
for f in /sys/devices/soc0/*; do
  if [ -f "$f" ]; then cp "$f" $BASE/socinfo/ 2>/dev/null; fi
done
echo "socinfo count: $(ls $BASE/socinfo | wc -l)"
rm -rf $TMP
echo "config: $(ls $BASE/sensors/config | wc -l) registry: $(ls $BASE/sensors/registry | wc -l)"
du -sh $BASE
ls -la $BASE
'
echo RC=$?
