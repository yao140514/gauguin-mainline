#!/bin/sh
# 按 blkid 检测的文件系统类型自动挂载 SD 卡 / U 盘
# 用法：automount-block.sh add|remove <内核设备名>
#   SD 卡 -> /mnt/sd    U 盘 -> /mnt/usb
DEV="$2"
ACTION="$1"

case "$DEV" in
mmcblk*)
	MP=/mnt/sd
	;;
sd*)
	MP=/mnt/usb
	;;
*)
	exit 0
	;;
esac

if [ "$ACTION" = "remove" ]; then
	umount "$MP" 2>/dev/null
	exit 0
fi

[ -b "/dev/$DEV" ] || exit 0

# 等分区表/驱动就绪
i=0
while [ $i -lt 5 ]; do
	TYPE=$(blkid -o value -s TYPE "/dev/$DEV" 2>/dev/null)
	[ -n "$TYPE" ] && break
	i=$((i + 1))
	sleep 1
done
[ -n "$TYPE" ] || exit 0

case "$TYPE" in
ntfs)
	FSTYPE=ntfs3
	OPTS="uid=1000,gid=1000,umask=0022"
	;;
exfat | vfat)
	FSTYPE=$TYPE
	OPTS="uid=1000,gid=1000,umask=0022"
	;;
esac

[ -n "$FSTYPE" ] || FSTYPE=$TYPE

mkdir -p "$MP"
if mountpoint -q "$MP"; then
	umount "$MP" 2>/dev/null
fi

if [ -n "$OPTS" ]; then
	mount -t "$FSTYPE" -o "$OPTS" "/dev/$DEV" "$MP" 2>/dev/null \
		|| mount "/dev/$DEV" "$MP" 2>/dev/null
else
	mount -t "$FSTYPE" "/dev/$DEV" "$MP" 2>/dev/null \
		|| mount "/dev/$DEV" "$MP" 2>/dev/null
fi

logger -t gauguin-automount "mounted /dev/$DEV ($FSTYPE) on $MP" 2>/dev/null
