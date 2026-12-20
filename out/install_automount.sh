#!/bin/sh
# 安装 SD/U 盘自动挂载：udev 规则 + 脚本，并把 fstab 里的固定 UUID 条目注释掉
set -e

TS=$(date +%m%d-%H%M)

echo "== 1) 备份"
cp -a /etc/fstab /etc/fstab.bak-udev-$TS
[ -f /usr/local/sbin/automount-block.sh ] && cp -a /usr/local/sbin/automount-block.sh /usr/local/sbin/automount-block.sh.bak-$TS || true

echo "== 2) 安装脚本与规则"
install -m 0755 /root/automount-block.sh /usr/local/sbin/automount-block.sh
install -m 0644 /root/90-gauguin-automount.rules /etc/udev/rules.d/90-gauguin-automount.rules

echo "== 3) 注释 fstab 固定条目（改由 udev 负责）"
sed -i 's|^UUID=B02A-D1F9|#UUID=B02A-D1F9|' /etc/fstab
grep -n "mmcblk\|/mnt/sd" /etc/fstab || echo "(fstab 已无固定 SD 条目)"

echo "== 4) 重载 udev 并手动触发一次"
udevadm control --reload-rules
udevadm trigger --subsystem-match=block --action=add || true
sleep 3

echo "== 5) 结果"
mount | grep -E "/mnt/sd|/mnt/usb" || echo "(未挂载)"
lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINT | grep -E "mmcblk|sd[a-z]$"
