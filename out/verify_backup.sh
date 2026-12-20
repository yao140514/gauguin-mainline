#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
echo "=== device-side hashes ==="
$SSH 'bash -s' < $WS/out/remote_verify_hashes.sh
echo "=== PC-side hashes (same ranges) ==="
echo -n "boot dump first 128MiB: "; sha256sum $WS/backup/boot_mainline_144_20261219.img
cd $WS/backup
echo -n "userdata dump first 4831741952 bytes: "
head -c 4831741952 userdata_ubuntu_1219c_20261219.img | sha256sum
echo VERIFY_BACKUP_DONE
