#!/bin/bash
T=/home/yao14/gauguin/tmp
D=$T/rootfs_unpack/usr/lib/firefox
echo "--- before ---"
sudo ls -la $D | grep -i xul
sudo cp $T/fxdeb/usr/lib/firefox/libxul.so $D/libxul.so
sudo chown root:root $D/libxul.so
sudo chmod 644 $D/libxul.so
sudo touch -d '2026-12-14 23:49:21 +0800' $D/libxul.so
sudo rm -f $D/.libxul.so.*
echo "--- after ---"
sudo ls -la $D | grep -i xul
sudo stat -c '%U:%G %a %s %y' $D/libxul.so
sudo sha256sum $D/libxul.so
sudo rm -rf $T/fxdeb
echo "--- rsync progress ---"
grep -E 'RSYNC_DONE|RSYNC_GIVEUP|attempt .* rc=' $T/rsync_root2.log | tail -2
tail -1 $T/rsync_root2.log | cut -c1-90
sudo du -sm $T/rootfs_unpack | cut -f1
