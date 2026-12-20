#!/bin/bash
# 用法: run_tone_test.sh <mode> [dur] [freq]
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
$SCP $WS/out/tone_test.sh root@192.168.0.56:/tmp/tone_test.sh
$SSH root@192.168.0.56 "sh /tmp/tone_test.sh '$1' '${2:-10}' '${3:-440}'"
echo RC=$?
