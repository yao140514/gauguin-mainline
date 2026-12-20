#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
$SCP $WS/out/lohifi_play15.sh root@192.168.0.56:/tmp/lohifi_play15.sh
$SSH root@192.168.0.56 'sh /tmp/lohifi_play15.sh'
echo RC=$?
