#!/bin/bash
# 启动设备端 dmesg 落盘循环 → 等崩溃重启 → 读取最后的内核日志
OUT=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
wait_ssh() {
	for i in $(seq 1 40); do
		if ssh -o BatchMode=yes -o ConnectTimeout=5 root@192.168.0.56 true 2>/dev/null; then
			return 0
		fi
		sleep 4
	done
	return 1
}
wait_ssh || { echo NO_SSH; exit 1; }
scp -o BatchMode=yes $OUT/start_kmsg_logger.sh root@192.168.0.56:/root/
ssh -o BatchMode=yes root@192.168.0.56 'sh /root/start_kmsg_logger.sh'
echo "--- waiting for crash+reboot ---"
sleep 75
wait_ssh || { echo NO_SSH_AFTER; exit 1; }
echo "=== kmsg_last.log after reboot ==="
ssh -o BatchMode=yes root@192.168.0.56 'echo uptime:; uptime; echo ---; tail -70 /root/kmsg_last.log'
