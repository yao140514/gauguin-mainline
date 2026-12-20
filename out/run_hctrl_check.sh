#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
$SCP $WS/out/hctrl_check.sh root@192.168.0.56:/tmp/hctrl_check.sh
$SSH root@192.168.0.56 'sh /tmp/hctrl_check.sh'
echo RC=$?
