#!/bin/sh
# 挂载 SD 卡（exFAT）并验证读写
mkdir -p /mnt/sd
mount -t exfat /dev/mmcblk0p1 /mnt/sd 2>&1 || mount /dev/mmcblk0p1 /mnt/sd 2>&1
if mountpoint -q /mnt/sd; then
	echo "MOUNT_OK"
	df -h /mnt/sd | tail -1
	echo "--- 顶层内容 ---"
	ls -la /mnt/sd | head -15
	echo "--- 写测试 ---"
	echo "gauguin-mainline-test $(date)" > /mnt/sd/.mainline_rw_test
	cat /mnt/sd/.mainline_rw_test && rm -f /mnt/sd/.mainline_rw_test && echo "RW_OK"
else
	echo "MOUNT_FAIL"
fi
