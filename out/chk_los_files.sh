#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
echo "=== LOS files sha256 ==="
sha256sum $WS/out/los-boot-20261219.img $WS/out/los-dtbo-20261219.img
echo "=== file types ==="
file $WS/out/los-boot-20261219.img $WS/out/los-dtbo-20261219.img
echo "=== device partitions ==="
$SSH 'bash -s' < $WS/out/remote_chk_los_parts.sh
echo CHK_LOS_FILES_DONE
