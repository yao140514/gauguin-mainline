#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
$SCP $WS/out/diag144b.sh root@192.168.0.56:/tmp/diag144b.sh
$SSH root@192.168.0.56 'sh /tmp/diag144b.sh'
echo RC=$?
