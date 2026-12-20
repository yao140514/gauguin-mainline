#!/bin/sh
# 备份当前 boot 分区（/dev/sde55）再写入新镜像，并回读校验
# 用法（设备上）: sh /root/flash_boot_dd.sh /root/xxx.img
set -e

BOOTDEV=/dev/sde55
IMG="$1"
[ -n "$IMG" ] || { echo "用法: $0 <镜像路径>"; exit 1; }
[ -f "$IMG" ] || { echo "!! 镜像不存在: $IMG"; exit 1; }
TS=$(date +%m%d-%H%M)
BAK=/root/boot-sde55-backup-$TS.img

echo "== 1) 备份当前 boot 分区 -> $BAK"
dd if=$BOOTDEV of=$BAK bs=4M status=none conv=fsync
ls -la $BAK
sha256sum $BAK
sync

echo "== 2) 写入新镜像"
dd if="$IMG" of=$BOOTDEV bs=4M status=none conv=fsync
sync
echo "写入完成"

echo "== 3) 回读校验（仅镜像长度部分）"
SIZE=$(stat -c %s "$IMG")
SECT=$((SIZE / 512))
dd if=$BOOTDEV bs=512 count=$SECT status=none | sha256sum
sha256sum "$IMG"
