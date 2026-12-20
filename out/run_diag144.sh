#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
mkdir -p $WS/out/diag144
$SCP $WS/out/diag144.sh root@192.168.0.56:/tmp/diag144.sh
$SSH root@192.168.0.56 'sh /tmp/diag144.sh'
$SCP root@192.168.0.56:/tmp/wcd_play_144.txt $WS/out/diag144/
$SCP root@192.168.0.56:/tmp/rxmacro_play_144.txt $WS/out/diag144/
$SCP root@192.168.0.56:/tmp/swr_master_144.txt $WS/out/diag144/
$SCP root@192.168.0.56:/tmp/slave_144.txt $WS/out/diag144/
echo RC=$?
