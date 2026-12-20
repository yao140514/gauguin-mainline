#!/bin/bash
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
T=/home/yao14/gauguin/tmp/rootfs_sync
R=/home/yao14/gauguin/ubuntu/root
mkdir -p $T
$SSH 'cat /usr/local/bin/wait-ssc' > $T/wait-ssc
$SSH 'cat /usr/local/bin/spk-play' > $T/spk-play
$SSH 'cat /etc/systemd/system/wdt-feed.service' > $T/wdt-feed.service
$SSH 'cat /etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf' > $T/after-hexagon.conf
$SSH 'cat /etc/systemd/system/phosh.service.d/wait-iio.conf' > $T/wait-iio.conf
$SSH 'cat /var/lib/alsa/asound.state' > $T/asound.state
ls -l $T
if [ -d "$R/usr/local/bin" ]; then
  sudo cp $T/wait-ssc $R/usr/local/bin/wait-ssc
  sudo chmod 755 $R/usr/local/bin/wait-ssc
  sudo cp $T/spk-play $R/usr/local/bin/spk-play
  sudo chmod 755 $R/usr/local/bin/spk-play
  sudo cp $T/wdt-feed.service $R/etc/systemd/system/wdt-feed.service
  sudo chmod 644 $R/etc/systemd/system/wdt-feed.service
  sudo cp $T/after-hexagon.conf $R/etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf
  sudo cp $T/wait-iio.conf $R/etc/systemd/system/phosh.service.d/wait-iio.conf
  sudo cp $T/asound.state $R/var/lib/alsa/asound.state
  echo SYNC_OK
else
  echo "rootfs tree not found: $R"
fi
cp $T/wait-ssc /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/wait-ssc
cp $T/spk-play /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/spk-play
cp $T/wdt-feed.service /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/wdt-feed.service
cp $T/after-hexagon.conf /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/after-hexagon.conf
cp $T/wait-iio.conf /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/wait-iio.conf
echo DONE_SYNC
