#!/bin/bash
# 配置 Ubuntu rootfs：串口登录、USB 网络、weston 自启（在 chroot 内执行）
set -e
export DEBIAN_FRONTEND=noninteractive

echo "== 1. root 密码 =="
echo "root:gauguin" | chpasswd

echo "== 2. 主机名 / hosts =="
echo gauguin > /etc/hostname
cat > /etc/hosts <<EOF
127.0.0.1	localhost
127.0.1.1	gauguin
EOF

echo "== 3. fstab =="
cat > /etc/fstab <<EOF
/dev/sda35	/	ext4	defaults,noatime	0	1
tmpfs	/tmp	tmpfs	defaults	0	0
EOF

echo "== 4. USB 网卡（gadget 由 initramfs 建立）=="
mkdir -p /etc/systemd/network
cat > /etc/systemd/network/10-usb.network <<EOF
[Match]
Name=usb*

[Network]
Address=172.16.42.1/24
Address=192.168.137.2/24
ConfigureWithoutCarrier=yes
EOF

echo "== 5. weston 服务 =="
cat > /etc/systemd/system/weston.service <<'EOF'
[Unit]
Description=Weston Wayland compositor (DRM + pixman)
After=systemd-user-sessions.service
Conflicts=getty@tty1.service

[Service]
Type=simple
Environment=LIBSEAT_BACKEND=builtin
Environment=XDG_RUNTIME_DIR=/run/user/0
ExecStartPre=/bin/mkdir -p /run/user/0
ExecStart=/usr/bin/weston --backend=drm --renderer=pixman --tty=1 --idle-time=0 --log=/run/weston.log
Restart=always
RestartSec=3
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

echo "== 6. 启用服务 =="
systemctl enable systemd-networkd.service >/dev/null 2>&1 || true
systemctl enable serial-getty@ttyGS0.service >/dev/null 2>&1 || true
systemctl enable weston.service >/dev/null 2>&1 || true
systemd-machine-id-setup >/dev/null 2>&1 || true

echo "== 7. 关闭串口 getty 的欢迎横幅干扰 =="
mkdir -p /etc/systemd/system/serial-getty@ttyGS0.service.d
cat > /etc/systemd/system/serial-getty@ttyGS0.service.d/override.conf <<'EOF'
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin root --noclear %I $TERM
EOF

echo "== 检查 =="
ls -l /sbin/init /usr/bin/weston
dpkg -l weston systemd 2>/dev/null | tail -2
