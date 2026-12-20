#!/bin/sh
# 1) 验证 udisks2 自动挂载的 SD / U 盘读写
# 2) 移除自写的 udev 规则，避免双重挂载（保留 udisks2 统一管理）

echo "== 当前挂载 =="
mount | grep -E "/media/|/mnt/sd|/mnt/usb"

SD=$(mount | awk '/mmcblk0p1/ {print $3}' | head -1)
USB=$(mount | awk '/\/dev\/sdg1/ {print $3}' | head -1)

echo "== SD=$SD USB=$USB =="

for m in "$SD" "$USB"; do
	[ -n "$m" ] || continue
	echo "--- $m ---"
	ls "$m" | head -5
	echo "test $(date)" > "$m/.rw_test" 2>/dev/null \
		&& { echo "RW_OK $(cat "$m/.rw_test")"; rm -f "$m/.rw_test"; } \
		|| echo "RW_FAIL"
done

echo "== 移除自写 udev 规则（交给 udisks2）=="
if [ -f /etc/udev/rules.d/90-gauguin-automount.rules ]; then
	mv /etc/udev/rules.d/90-gauguin-automount.rules \
	   /root/90-gauguin-automount.rules.disabled
	udevadm control --reload-rules
	echo "udev 规则已停用"
else
	echo "无规则文件"
fi

echo "== 文件系统支持 =="
grep -E "exfat|ntfs3|vfat|ext4|btrfs|f2fs" /proc/filesystems | tr '\n' ' '
echo
