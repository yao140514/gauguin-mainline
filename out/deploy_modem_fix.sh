#!/bin/bash
set -e
O=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
R=/home/yao14/gauguin/ubuntu/root
S="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
SCP="scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
echo "== device: remove modem-data =="
$S 'systemctl disable --now modem-data.service 2>/dev/null || true; rm -f /etc/systemd/system/modem-data.service /usr/local/bin/modem-data-up /etc/systemd/system/multi-user.target.wants/modem-data.service; systemctl daemon-reload; echo REMOVED_OLD'
echo "== device: install modem-boot-fix + wait-iio-accel =="
$SCP $O/modem-boot-fix root@192.168.0.56:/usr/local/bin/modem-boot-fix
$SCP $O/modem-boot-fix.service root@192.168.0.56:/etc/systemd/system/modem-boot-fix.service
$SCP $O/wait-iio-accel.sh root@192.168.0.56:/usr/local/bin/wait-iio-accel
$S 'chmod 755 /usr/local/bin/modem-boot-fix /usr/local/bin/wait-iio-accel; chmod 644 /etc/systemd/system/modem-boot-fix.service; systemctl daemon-reload; systemctl enable --now modem-boot-fix.service; systemctl is-active modem-boot-fix.service'
echo "== device: drop-ins =="
$S 'mkdir -p /etc/systemd/system/phosh.service.d; printf "[Service]\nExecStartPre=/usr/local/bin/wait-iio-accel\n" > /etc/systemd/system/phosh.service.d/wait-iio.conf; mkdir -p /etc/systemd/system/iio-sensor-proxy.service.d; printf "[Unit]\nAfter=hexagonrpcd-adsp-sensorspd.service\nWants=hexagonrpcd-adsp-sensorspd.service\n" > /etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf; systemctl daemon-reload; echo DROPINS_OK'
echo "== copy ctnet.nmconnection back =="
$SCP root@192.168.0.56:/etc/NetworkManager/system-connections/ctnet.nmconnection $O/ctnet.nmconnection
head -30 $O/ctnet.nmconnection
echo "== rootfs tree sync =="
sudo rm -f $R/etc/systemd/system/modem-data.service $R/usr/local/bin/modem-data-up $R/etc/systemd/system/multi-user.target.wants/modem-data.service
sudo install -D -m 755 $O/modem-boot-fix $R/usr/local/bin/modem-boot-fix
sudo install -D -m 755 $O/wait-iio-accel.sh $R/usr/local/bin/wait-iio-accel
sudo install -D -m 644 $O/modem-boot-fix.service $R/etc/systemd/system/modem-boot-fix.service
sudo ln -sf /etc/systemd/system/modem-boot-fix.service $R/etc/systemd/system/multi-user.target.wants/modem-boot-fix.service
sudo install -D -m 600 $O/ctnet.nmconnection $R/etc/NetworkManager/system-connections/ctnet.nmconnection
sudo mkdir -p $R/etc/systemd/system/phosh.service.d
printf '[Service]\nExecStartPre=/usr/local/bin/wait-iio-accel\n' | sudo tee $R/etc/systemd/system/phosh.service.d/wait-iio.conf >/dev/null
sudo mkdir -p $R/etc/systemd/system/iio-sensor-proxy.service.d
printf '[Unit]\nAfter=hexagonrpcd-adsp-sensorspd.service\nWants=hexagonrpcd-adsp-sensorspd.service\n' | sudo tee $R/etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf >/dev/null
echo DEPLOY_MODEM_FIX_DONE
