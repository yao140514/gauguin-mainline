#!/bin/bash
# 安装 rmtfs（modem 的 EFS 文件代理）到 rootfs —— 分区模式
# modem 请求 /boot/modem_fs1 时，rmtfs 会打开 /dev/disk/by-partlabel/modemst1
# （rmtfs 的 partition_table 映射），与 Android 上的实际做法一致。
# 用法: sudo bash configure-rmtfs-rootfs.sh
set -e
R=/home/yao14/gauguin/ubuntu/root
SRC=/home/yao14/gauguin/dl/rmtfs-src/rmtfs-aarch64

install -Dm755 "$SRC" $R/usr/bin/rmtfs
mkdir -p $R/var/lib/rmtfs

cat > $R/etc/systemd/system/rmtfs.service <<"EOF"
[Unit]
Description=Qualcomm rmtfs (modem EFS proxy, partition mode)
After=local-fs.target
Before=modem-start.service

[Service]
Type=simple
# -P: 直接用 /dev/disk/by-partlabel 下的分区（modemst1/modemst2/fsc/fsg）
# -s: 启用 mss rproc 的 sync
ExecStart=/usr/bin/rmtfs -s -P
Restart=always
RestartSec=2

[Install]
WantedBy=multi-user.target
EOF

mkdir -p $R/etc/systemd/system/multi-user.target.wants
ln -sf /etc/systemd/system/rmtfs.service $R/etc/systemd/system/multi-user.target.wants/rmtfs.service

sed -i 's/^After=local-fs.target$/After=local-fs.target rmtfs.service/' \
    $R/etc/systemd/system/modem-start.service

echo "OK: rmtfs 已切换为分区模式 (-P)"
grep -E "ExecStart" $R/etc/systemd/system/rmtfs.service
