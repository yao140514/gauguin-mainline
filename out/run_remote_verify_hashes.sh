#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
$SSH 'bash -s' < $WS/out/remote_verify_hashes.sh
echo RC=$?
