#!/bin/bash
set -e
O=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
R=/home/yao14/gauguin/ubuntu/root
S="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null $O/modem-data-up root@192.168.0.56:/usr/local/bin/modem-data-up
scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null $O/modem-data.service root@192.168.0.56:/etc/systemd/system/modem-data.service
$S 'chmod 755 /usr/local/bin/modem-data-up; systemctl daemon-reload; systemctl enable modem-data.service 2>&1 | tail -1; systemctl is-enabled modem-data.service'
sudo install -D -m 755 $O/modem-data-up $R/usr/local/bin/modem-data-up
sudo install -D -m 644 $O/modem-data.service $R/etc/systemd/system/modem-data.service
sudo mkdir -p $R/etc/systemd/system/multi-user.target.wants
sudo ln -sf /etc/systemd/system/modem-data.service $R/etc/systemd/system/multi-user.target.wants/modem-data.service
echo DEPLOY_MODEM_DATA_DONE
