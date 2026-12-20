#!/bin/bash
# 等待设备崩溃重启后读取 pstore
sleep 150
for i in $(seq 1 30); do
	if ssh -o BatchMode=yes -o ConnectTimeout=6 root@192.168.0.56 true 2>/dev/null; then
		echo SSH_UP
		break
	fi
	sleep 6
done
cd /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
scp -o BatchMode=yes read_pstore.sh root@192.168.0.56:/root/
ssh -o BatchMode=yes root@192.168.0.56 'sh /root/read_pstore.sh'
