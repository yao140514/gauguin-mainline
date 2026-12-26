#!/bin/bash
set -e
T=/home/yao14/gauguin/tmp
IMG=$T/gauguin-rootfs-20261226.img
DIR=$T/rootfs_unpack
GZ=$T/gauguin-rootfs-20261226.img.gz
echo "=== unpack ==="
sudo rm -rf $DIR; sudo mkdir -p $DIR
sudo tar -C $DIR -xzpf $T/rootfs-20261226.tar.gz
echo "unpack_rc=$?"
sudo du -sh $DIR
echo "=== inject clean shadow (passwordless) & remove ssh keys ==="
sudo cp $T/rootfs-clean-shadow $DIR/etc/shadow
sudo chown root:shadow $DIR/etc/shadow 2>/dev/null || sudo chown root:root $DIR/etc/shadow
sudo chmod 640 $DIR/etc/shadow
sudo grep -E "^(root|gauguin):" $DIR/etc/shadow | cut -c1-26
sudo rm -rf $DIR/root/.ssh $DIR/home/gauguin/.ssh
sudo rm -rf $DIR/etc/netplan $DIR/etc/NetworkManager/system-connections/* 2>/dev/null || true
echo "=== mkfs.ext4 -d ==="
sudo rm -f $IMG
sudo truncate -s 5500M $IMG
sudo mkfs.ext4 -q -F -L userdata -U 33a5f299-b335-46c9-8b87-b0f6240f8354 -O 64bit -m 1 -d $DIR $IMG
echo "mkfs_rc=$?"
sudo e2fsck -fn $IMG | tail -2
ls -la $IMG
echo "=== gzip ==="
gzip -1 -c $IMG > $GZ
ls -la $GZ
sha256sum $GZ
echo BUILD_ROOTFS_IMG_DONE
