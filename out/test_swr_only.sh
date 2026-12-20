#!/bin/bash
# 刷 swr-only 变体（apps37）并观察稳定性（超过 43s 即说明 swr 控制器本身不导致复位）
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
cd /home/yao14/gauguin/out
cp boot.img boot-apps37-swr.img && sha256sum boot-apps37-swr.img
scp -o BatchMode=yes boot-apps37-swr.img root@192.168.0.56:/root/
ssh -o BatchMode=yes root@192.168.0.56 'sh /root/flash_boot_dd.sh /root/boot-apps37-swr.img' || { echo FLASH_FAIL; exit 1; }
ssh -o BatchMode=yes root@192.168.0.56 'sync; reboot' 2>/dev/null
echo "--- flashed apps37, waiting boot ---"
sleep 22
wait_ssh || { echo NO_SSH_AFTER; exit 1; }
echo "=== first ssh ==="
ssh -o BatchMode=yes root@192.168.0.56 'uptime'
sleep 25
echo "=== +25s ==="
ssh -o BatchMode=yes -o ConnectTimeout=6 root@192.168.0.56 'uptime' 2>&1 || echo SSH_LOST
sleep 25
echo "=== +50s ==="
ssh -o BatchMode=yes -o ConnectTimeout=6 root@192.168.0.56 'uptime; journalctl --list-boots 2>/dev/null | tail -2' 2>&1 || echo SSH_LOST
