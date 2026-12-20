#!/bin/bash
# 1) 尝试 ssh reboot；2) 等 ssh 恢复后第一时刻直接刷回 apps32
timeout 20 ssh -o BatchMode=yes -o ConnectTimeout=5 root@192.168.0.56 'reboot' 2>/dev/null
echo "reboot requested, waiting..."
sleep 18
for i in $(seq 1 80); do
	if ssh -o BatchMode=yes -o ConnectTimeout=2 root@192.168.0.56 true 2>/dev/null; then
		echo "SSH_READY"
		break
	fi
	sleep 1
done
ssh -o BatchMode=yes -o ConnectTimeout=6 root@192.168.0.56 'sh /root/flash_boot_dd.sh /root/boot-apps32-sound2.img && sync && reboot' 2>&1 | tail -4
echo "FLASH_ISSUED"
