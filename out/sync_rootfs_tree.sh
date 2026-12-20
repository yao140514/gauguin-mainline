#!/bin/bash
set -e
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
R=/home/yao14/gauguin/ubuntu/root
BK=/home/yao14/gauguin/ubuntu/root_backup_sync28
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"

echo "=== 1. 拉取设备端最终文件 ==="
mkdir -p $WS/out/sync28
$SCP root@192.168.0.56:/etc/NetworkManager/system-connections/ctnet.nmconnection $WS/out/sync28/ctnet.nmconnection
$SCP root@192.168.0.56:/usr/local/bin/modem-boot-fix $WS/out/sync28/modem-boot-fix
$SCP root@192.168.0.56:/usr/local/bin/wait-iio-accel $WS/out/sync28/wait-iio-accel
$SCP root@192.168.0.56:/etc/systemd/system/phosh.service.d/wait-iio.conf $WS/out/sync28/wait-iio.conf
$SCP root@192.168.0.56:/etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf $WS/out/sync28/after-hexagon.conf
ls -la $WS/out/sync28/

echo "=== 2. 备份 rootfs 树中将要改动的文件 ==="
mkdir -p $BK
cd $R
for f in etc/systemd/system/modem-data.service usr/local/bin/modem-data-up \
         etc/systemd/system/multi-user.target.wants/modem-data.service \
         usr/local/bin/modem-boot-fix usr/local/bin/wait-iio-accel \
         etc/systemd/system/modem-boot-fix.service \
         etc/systemd/system/multi-user.target.wants/modem-boot-fix.service \
         etc/systemd/system/phosh.service.d/wait-iio.conf \
         etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf \
         etc/NetworkManager/system-connections/ctnet.nmconnection; do
  if [ -e "$f" ] || [ -L "$f" ]; then
    cp -a --parents "$f" "$BK/" 2>/dev/null || true
    echo "EXIST+BAK $f"
  else
    echo "MISSING   $f"
  fi
done

echo "=== 3. 删除旧的 modem-data 残留 ==="
rm -f $R/etc/systemd/system/modem-data.service \
      $R/usr/local/bin/modem-data-up \
      $R/etc/systemd/system/multi-user.target.wants/modem-data.service

echo "=== 4. 安装新文件 ==="
install -m 755 $WS/out/sync28/modem-boot-fix    $R/usr/local/bin/modem-boot-fix
install -m 755 $WS/out/sync28/wait-iio-accel    $R/usr/local/bin/wait-iio-accel
install -m 644 $WS/out/modem-boot-fix.service   $R/etc/systemd/system/modem-boot-fix.service
mkdir -p $R/etc/systemd/system/multi-user.target.wants
ln -sf ../modem-boot-fix.service $R/etc/systemd/system/multi-user.target.wants/modem-boot-fix.service
mkdir -p $R/etc/systemd/system/phosh.service.d
install -m 644 $WS/out/sync28/wait-iio.conf     $R/etc/systemd/system/phosh.service.d/wait-iio.conf
mkdir -p $R/etc/systemd/system/iio-sensor-proxy.service.d
install -m 644 $WS/out/sync28/after-hexagon.conf $R/etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf
mkdir -p $R/etc/NetworkManager/system-connections
install -m 600 $WS/out/sync28/ctnet.nmconnection $R/etc/NetworkManager/system-connections/ctnet.nmconnection

echo "=== 5. 验证 rootfs 树 ==="
ls -la $R/usr/local/bin/modem-boot-fix $R/usr/local/bin/wait-iio-accel
ls -la $R/etc/systemd/system/modem-boot-fix.service $R/etc/systemd/system/multi-user.target.wants/modem-boot-fix.service
ls -la $R/etc/systemd/system/phosh.service.d/wait-iio.conf $R/etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf
ls -la $R/etc/NetworkManager/system-connections/
echo "--- modem-data residue check ---"
ls $R/etc/systemd/system/modem-data.service $R/usr/local/bin/modem-data-up $R/etc/systemd/system/multi-user.target.wants/modem-data.service 2>&1 || true
echo "--- modem_pr count ---"
find $R/lib/firmware/qcom/modem_pr -type f 2>/dev/null | wc -l
echo "--- symlink target ---"
readlink $R/etc/systemd/system/multi-user.target.wants/modem-boot-fix.service
echo "--- ctnet content ---"
cat $R/etc/NetworkManager/system-connections/ctnet.nmconnection
echo SYNC_TREE_DONE
