#!/bin/bash
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
T=/home/yao14/gauguin/tmp/rootfs_sync
R=/home/yao14/gauguin/ubuntu/root
W=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
mkdir -p $T
$SSH 'cat /usr/local/bin/spk-route-on.sh' > $T/spk-route-on.sh
$SSH 'cat /etc/systemd/system/spk-route.service' > $T/spk-route.service
cp $T/spk-route-on.sh $W/spk-route-on.sh
cp $T/spk-route.service $W/spk-route.service
if [ -d "$R/etc/systemd/system" ]; then
  sudo cp $T/spk-route-on.sh $R/usr/local/bin/spk-route-on.sh
  sudo chmod 755 $R/usr/local/bin/spk-route-on.sh
  sudo cp $T/spk-route.service $R/etc/systemd/system/spk-route.service
  sudo chmod 644 $R/etc/systemd/system/spk-route.service
  sudo mkdir -p $R/etc/systemd/system/multi-user.target.wants
  sudo ln -sf /etc/systemd/system/spk-route.service $R/etc/systemd/system/multi-user.target.wants/spk-route.service
  echo SYNC_SPKROUTE_OK
fi
echo DONE_SPKROUTE_SYNC
