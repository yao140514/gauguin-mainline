#!/bin/bash
set -e
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
R=/home/yao14/gauguin/ubuntu/root
BK=/home/yao14/gauguin/ubuntu/root_backup_sync28

echo "=== 3. 删除旧的 modem-data 残留 (sudo) ==="
sudo rm -f $R/etc/systemd/system/modem-data.service \
           $R/usr/local/bin/modem-data-up \
           $R/etc/systemd/system/multi-user.target.wants/modem-data.service

echo "=== 4. 安装新文件 (sudo) ==="
sudo install -m 755 $WS/out/sync28/modem-boot-fix    $R/usr/local/bin/modem-boot-fix
sudo install -m 755 $WS/out/sync28/wait-iio-accel    $R/usr/local/bin/wait-iio-accel
sudo install -m 644 $WS/out/modem-boot-fix.service   $R/etc/systemd/system/modem-boot-fix.service
sudo mkdir -p $R/etc/systemd/system/multi-user.target.wants
sudo ln -sf ../modem-boot-fix.service $R/etc/systemd/system/multi-user.target.wants/modem-boot-fix.service
sudo mkdir -p $R/etc/systemd/system/phosh.service.d
sudo install -m 644 $WS/out/sync28/wait-iio.conf     $R/etc/systemd/system/phosh.service.d/wait-iio.conf
sudo mkdir -p $R/etc/systemd/system/iio-sensor-proxy.service.d
sudo install -m 644 $WS/out/sync28/after-hexagon.conf $R/etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf
sudo mkdir -p $R/etc/NetworkManager/system-connections
sudo install -m 600 $WS/out/sync28/ctnet.nmconnection $R/etc/NetworkManager/system-connections/ctnet.nmconnection

echo "=== 5. 验证 rootfs 树 ==="
ls -la $R/usr/local/bin/modem-boot-fix $R/usr/local/bin/wait-iio-accel
ls -la $R/etc/systemd/system/modem-boot-fix.service $R/etc/systemd/system/multi-user.target.wants/modem-boot-fix.service
ls -la $R/etc/systemd/system/phosh.service.d/wait-iio.conf $R/etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf
sudo ls -la $R/etc/NetworkManager/system-connections/
echo "--- modem-data residue check ---"
ls $R/etc/systemd/system/modem-data.service $R/usr/local/bin/modem-data-up $R/etc/systemd/system/multi-user.target.wants/modem-data.service 2>&1 || true
echo "--- modem_pr count ---"
sudo find $R/lib/firmware/qcom/modem_pr -type f 2>/dev/null | wc -l
echo "--- symlink target ---"
readlink $R/etc/systemd/system/multi-user.target.wants/modem-boot-fix.service
echo "--- ctnet content ---"
sudo cat $R/etc/NetworkManager/system-connections/ctnet.nmconnection
echo "--- owner check ---"
stat -c '%U:%G %a %n' $R/usr/local/bin/modem-boot-fix $R/usr/local/bin/wait-iio-accel $R/etc/systemd/system/modem-boot-fix.service $R/etc/NetworkManager/system-connections/ctnet.nmconnection $R/etc/systemd/system/phosh.service.d/wait-iio.conf $R/etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf
echo SYNC_TREE2_DONE
