#!/bin/bash
which debugfs
for f in \
  /home/yao14/gauguin/ubuntu/rootfs.img \
  /home/yao14/gauguin/ubuntu/rootfs2.img \
  /home/yao14/gauguin/ubuntu/wlfw3.img \
  /home/yao14/gauguin/ubuntu/wlfw4.img \
  /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/rootfs-ubuntu-weston.img \
  /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/rootfs.img; do
    if [ -f "$f" ]; then
        v=$(sudo debugfs -R 'cat /etc/os-release' "$f" 2>/dev/null | head -1)
        echo "$(basename $f) [$(( $(stat -c%s "$f")/1048576 ))MB] => $v"
    fi
done
echo "=== ubuntu/root tree ==="
head -1 /home/yao14/gauguin/ubuntu/root/etc/os-release
ls /home/yao14/gauguin/ubuntu/root/etc/systemd/network/ 2>/dev/null
