#!/bin/bash
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
T=/home/yao14/gauguin/tmp/rootfs_sync
R=/home/yao14/gauguin/ubuntu/root
W=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
mkdir -p $T
$SSH 'dmesg | tail -2; echo ---; ps auxww | grep "exec 3" | grep -v grep | head -2'
$SSH 'cat /etc/pipewire/pipewire.conf.d/70-gauguin-alsa-sink.conf' > $T/70-gauguin-alsa-sink.conf
$SSH 'cat /usr/local/bin/spk-route-on.sh' > $T/spk-route-on.sh
$SSH 'cat /etc/systemd/system/spk-route.service' > $T/spk-route.service
$SSH 'cat /etc/systemd/system/wdt-feed.service' > $T/wdt-feed.service
$SSH 'cat /var/lib/alsa/asound.state' > $T/asound.state
cp $T/70-gauguin-alsa-sink.conf $T/spk-route-on.sh $T/spk-route.service $T/wdt-feed.service $W/
if [ -d "$R/etc" ]; then
  sudo mkdir -p $R/etc/pipewire/pipewire.conf.d
  sudo cp $T/70-gauguin-alsa-sink.conf $R/etc/pipewire/pipewire.conf.d/70-gauguin-alsa-sink.conf
  sudo cp $T/spk-route-on.sh $R/usr/local/bin/spk-route-on.sh
  sudo chmod 755 $R/usr/local/bin/spk-route-on.sh
  sudo cp $T/spk-route.service $R/etc/systemd/system/spk-route.service
  sudo cp $T/wdt-feed.service $R/etc/systemd/system/wdt-feed.service
  sudo cp $T/asound.state $R/var/lib/alsa/asound.state
  echo SYNC_FINAL_OK
fi
echo DONE_FINAL_SYNC
