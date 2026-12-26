#!/bin/bash
set -e
T=/home/yao14/gauguin/tmp
DIR=$T/rootfs_unpack
F=/mnt/f
IMG=$F/gauguin-rootfs-20261226.img
XZ=$F/gauguin-rootfs-20261226.img.xz

echo "=== precheck ==="
sudo test -f $DIR/etc/passwd
sudo test -f $DIR/usr/bin/bash
sudo du -sh $DIR
df -h $F | tail -1
df -h $T | tail -1

echo "=== inject clean shadow (passwordless) & remove secrets ==="
sudo cp $T/rootfs-clean-shadow $DIR/etc/shadow
sudo chown root:shadow $DIR/etc/shadow 2>/dev/null || sudo chown root:root $DIR/etc/shadow
sudo chmod 640 $DIR/etc/shadow
sudo grep -E "^(root|gauguin):" $DIR/etc/shadow | cut -c1-24
sudo rm -rf $DIR/root/.ssh $DIR/home/gauguin/.ssh
sudo rm -rf $DIR/etc/netplan
sudo rm -rf $DIR/etc/NetworkManager/system-connections
sudo rm -f $DIR/root/.bash_history $DIR/home/gauguin/.bash_history $DIR/root/.zsh_history $DIR/home/gauguin/.zsh_history
echo "--- remove runtime sockets ---"
sudo find $DIR -type s -print -delete
echo "--- ownership spot check (expect root:root) ---"
sudo stat -c '%U:%G %a %n' $DIR/etc/shadow $DIR/usr/bin/bash $DIR/etc/passwd
if sudo test -e $DIR/usr/bin/sudo; then sudo stat -c '%U:%G %a %n' $DIR/usr/bin/sudo; else echo "no /usr/bin/sudo (device has none, ok)"; fi
echo "--- ensures excluded paths absent ---"
sudo ls -d $DIR/etc/netplan $DIR/etc/NetworkManager/system-connections $DIR/root/.ssh 2>&1 || true

echo "=== mkfs.ext4 -d ==="
sudo rm -f $IMG
sudo truncate -s 6000M $IMG
time sudo mkfs.ext4 -q -F -L userdata -U 33a5f299-b335-46c9-8b87-b0f6240f8354 -O 64bit -m 1 -d $DIR $IMG
echo "mkfs_rc=$?"
sudo e2fsck -fn $IMG | tail -2
ls -la $IMG

echo "=== xz -T0 -6 ==="
time sudo xz -T0 -6 -c $IMG > $XZ
ls -la $XZ
sudo sha256sum $XZ | tee $XZ.sha256
echo BUILD_ROOTFS_IMG_DONE
