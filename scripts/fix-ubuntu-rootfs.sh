#!/bin/bash
# 修正 Ubuntu rootfs：weston 去掉 --tty、加 consolehub 服务、关闭终端转义
set -e
R=/home/yao14/gauguin/ubuntu/root

echo "== weston.service（去掉 --tty=1）=="
tee "$R/etc/systemd/system/weston.service" >/dev/null <<'EOF'
[Unit]
Description=Weston Wayland compositor (DRM + pixman)
After=systemd-user-sessions.service
Conflicts=getty@tty1.service

[Service]
Type=simple
Environment=LIBSEAT_BACKEND=builtin
Environment=XDG_RUNTIME_DIR=/run/user/0
ExecStartPre=/bin/mkdir -p /run/user/0
ExecStart=/usr/bin/weston --backend=drm --renderer=pixman --idle-time=0 --log=/run/weston.log
Restart=always
RestartSec=3
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

echo "== consolehub.service（telnet :23）=="
tee "$R/etc/systemd/system/consolehub.service" >/dev/null <<'EOF'
[Unit]
Description=Console hub - pty shell shared over telnet port 23
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/consolehub
Restart=always
RestartSec=2

[Install]
WantedBy=multi-user.target
EOF
ln -sf /etc/systemd/system/consolehub.service \
	"$R/etc/systemd/system/multi-user.target.wants/consolehub.service"

echo "== 关闭 bracketed paste / systemd 超链接 =="
grep -q "enable-bracketed-paste" "$R/etc/bash.bashrc" 2>/dev/null || cat >> "$R/etc/bash.bashrc" <<'EOF'

# 串口终端兼容：关闭括号粘贴与 systemd 颜色/超链接
bind "set enable-bracketed-paste off" 2>/dev/null
export SYSTEMD_COLORS=0
export SYSTEMD_URLIFY=0
EOF
cat > "$R/etc/environment" <<'EOF'
SYSTEMD_COLORS=0
SYSTEMD_URLIFY=0
EOF

echo "== 检查 =="
ls -l "$R/usr/local/bin/consolehub"
grep -c "tty=1" "$R/etc/systemd/system/weston.service" || true
ls -l "$R/etc/systemd/system/multi-user.target.wants/consolehub.service"
