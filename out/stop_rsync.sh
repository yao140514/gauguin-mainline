#!/bin/bash
pkill -f 'rsync_rootfs.sh' 2>/dev/null
pkill -f 'rsync -aH' 2>/dev/null
sleep 1
sudo rm -rf /home/yao14/gauguin/tmp/rootfs_unpack
sudo mkdir -p /root/.ssh
if [ -f /home/yao14/.ssh/id_ed25519 ]; then
  sudo install -m 600 -o root -g root /home/yao14/.ssh/id_ed25519 /root/.ssh/id_ed25519
  echo "root key installed"
fi
sudo ls -la /root/.ssh
echo "stopped & cleaned"
