#!/bin/bash
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
T=/home/yao14/gauguin/tmp/rootfs_sync
R=/home/yao14/gauguin/ubuntu/root
W=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
mkdir -p $T
$SSH 'cat /etc/pipewire/pipewire.conf.d/70-gauguin-alsa-sink.conf' > $T/70-gauguin-alsa-sink.conf
$SSH 'cat /usr/local/bin/spk-route-on.sh' > $T/spk-route-on.sh
$SSH 'cat /etc/systemd/system/spk-route.service' > $T/spk-route.service
$SSH 'cat /var/lib/alsa/asound.state' > $T/asound.state
cp $T/70-gauguin-alsa-sink.conf $W/70-gauguin-alsa-sink.conf
cp $T/spk-route-on.sh $W/spk-route-on.sh
cp $T/spk-route.service $W/spk-route.service
if [ -d "$R/etc" ]; then
  sudo mkdir -p $R/etc/pipewire/pipewire.conf.d
  sudo cp $T/70-gauguin-alsa-sink.conf $R/etc/pipewire/pipewire.conf.d/70-gauguin-alsa-sink.conf
  sudo cp $T/spk-route-on.sh $R/usr/local/bin/spk-route-on.sh
  sudo chmod 755 $R/usr/local/bin/spk-route-on.sh
  sudo cp $T/spk-route.service $R/etc/systemd/system/spk-route.service
  sudo cp $T/asound.state $R/var/lib/alsa/asound.state
  echo SYNC_PW_OK
fi
echo DONE_PW_SYNC
