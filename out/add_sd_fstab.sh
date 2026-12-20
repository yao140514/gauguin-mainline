#!/bin/sh
# 把 SD 卡（exFAT）加入 /etc/fstab，开机自动挂载到 /mnt/sd
set -e
if grep -q "B02A-D1F9" /etc/fstab; then
	echo "fstab already has sd entry"
	exit 0
fi
mkdir -p /mnt/sd
printf 'UUID=B02A-D1F9\t/mnt/sd\texfat\tdefaults,nofail,uid=1000,gid=1000,umask=0022\t0\t2\n' >> /etc/fstab
echo "--- new fstab tail ---"
tail -3 /etc/fstab
systemctl daemon-reload 2>/dev/null || true
mount -a 2>&1 || true
mountpoint -q /mnt/sd && echo "AUTO_MOUNT_OK" || echo "AUTO_MOUNT_FAIL"
