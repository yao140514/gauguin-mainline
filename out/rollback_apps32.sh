#!/bin/bash
# 等设备上线后立刻回滚到 apps32（稳定）并重启
for i in $(seq 1 60); do
	if ssh -o BatchMode=yes -o ConnectTimeout=4 root@192.168.0.56 true 2>/dev/null; then
		echo SSH_UP
		break
	fi
	sleep 3
done
ssh -o BatchMode=yes -o ConnectTimeout=8 root@192.168.0.56 'sh /root/flash_boot_dd.sh /root/boot-apps32-sound2.img' && ssh -o BatchMode=yes root@192.168.0.56 'sync; reboot' 2>/dev/null
echo ROLLBACK_ISSUED
