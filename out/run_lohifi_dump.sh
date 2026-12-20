#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
mkdir -p $WS/out/lohifi_dump
$SCP $WS/out/lohifi_dump.sh root@192.168.0.56:/tmp/lohifi_dump.sh
$SSH root@192.168.0.56 'sh /tmp/lohifi_dump.sh'
$SCP root@192.168.0.56:/tmp/wcd_play_lo.txt $WS/out/lohifi_dump/
$SCP root@192.168.0.56:/tmp/rxmacro_play_lo.txt $WS/out/lohifi_dump/
$SCP root@192.168.0.56:/tmp/pcm_play_lo.txt $WS/out/lohifi_dump/
ls -la $WS/out/lohifi_dump/
echo RC=$?
