#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
echo "=== scp LOS files to device ==="
$SCP $WS/out/los-boot-20261219.img root@192.168.0.56:/root/los-boot.img
$SCP $WS/out/los-dtbo-20261219.img root@192.168.0.56:/root/los-dtbo.img
echo "=== sha256 on device ==="
$SSH 'sha256sum /root/los-boot.img /root/los-dtbo.img'
echo "=== flash boot/dtbo ==="
$SSH 'bash -s' < $WS/out/remote_flash_los_parts.sh
echo RC=$?
