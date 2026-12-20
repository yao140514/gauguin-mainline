#!/bin/bash
# 刷 apps35（codec 镜像）+ mask 后的 rootfs → 观察是否仍 ~43s 复位
OUT=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
wait_ssh() {
	for i in $(seq 1 60); do
		if ssh -o BatchMode=yes -o ConnectTimeout=4 root@192.168.0.56 true 2>/dev/null; then
			return 0
		fi
		sleep 3
	done
	return 1
}
wait_ssh || { echo NO_SSH; exit 1; }
ssh -o BatchMode=yes root@192.168.0.56 'sh /root/flash_boot_dd.sh /root/boot-apps35-pstore.img' || { echo FLASH_FAIL; exit 1; }
ssh -o BatchMode=yes root@192.168.0.56 'sync; reboot' 2>/dev/null
echo "--- flashed, waiting boot ---"
sleep 25
wait_ssh || { echo NO_SSH_AFTER; exit 1; }
echo "=== at ~first ssh ==="
ssh -o BatchMode=yes root@192.168.0.56 'uptime; ps aux | grep -cE "[p]ipewire|[w]ireplumber"; ps aux | grep -E "[p]ipewire|[w]ireplumber" | head -3'
sleep 30
echo "=== after 30s ==="
ssh -o BatchMode=yes -o ConnectTimeout=6 root@192.168.0.56 'uptime' 2>&1 || echo SSH_LOST_REBOOTED
sleep 25
echo "=== after another 25s ==="
ssh -o BatchMode=yes -o ConnectTimeout=6 root@192.168.0.56 'uptime; journalctl --list-boots 2>/dev/null | tail -2' 2>&1 || echo SSH_LOST_AGAIN
