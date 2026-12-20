#!/bin/bash
# 配置 Ubuntu rootfs：weston 优先 GPU 渲染（失败回退 pixman）+ GPU 自检脚本
# 用法: sudo bash configure-gpu-rootfs.sh
set -e
R=/home/yao14/gauguin/ubuntu/root

cp -a $R/etc/systemd/system/weston.service $R/etc/systemd/system/weston.service.bak-gpu

cat > $R/usr/local/bin/weston-gpu-start <<"EOF"
#!/bin/sh
# 优先 GPU（freedreno/msm）渲染，失败自动回退 pixman
export LIBSEAT_BACKEND=builtin
export XDG_RUNTIME_DIR=/run/user/0

if [ -e /dev/dri/renderD128 ]; then
    /usr/bin/weston --backend=drm --renderer=gl --idle-time=0 --log=/run/weston-gl.log
    rc=$?
    if [ $rc -eq 0 ]; then
        exit 0
    fi
    echo "weston gl renderer failed rc=$rc, fallback to pixman" >&2
fi

exec /usr/bin/weston --backend=drm --renderer=pixman --idle-time=0 --log=/run/weston.log
EOF
chmod +x $R/usr/local/bin/weston-gpu-start

cat > $R/usr/local/bin/gpu-info <<"EOF"
#!/bin/sh
echo "=== /dev/dri ==="
ls -l /dev/dri/ 2>&1
echo "=== DRM 设备 ==="
cat /sys/class/drm/card0/device/uevent 2>/dev/null
echo "=== dmesg GPU ==="
dmesg | grep -iE "adreno|a6xx|a619|gpu|zap|msm-dpu|freedreno" | tail -40
echo "=== weston 日志 ==="
tail -30 /run/weston-gl.log 2>/dev/null || echo "无 /run/weston-gl.log"
EOF
chmod +x $R/usr/local/bin/gpu-info

cat > $R/etc/systemd/system/weston.service <<"EOF"
[Unit]
Description=Weston Wayland compositor (DRM, GL with pixman fallback)
After=systemd-user-sessions.service
Conflicts=getty@tty1.service

[Service]
Type=simple
Environment=LIBSEAT_BACKEND=builtin
Environment=XDG_RUNTIME_DIR=/run/user/0
ExecStartPre=/bin/mkdir -p /run/user/0
ExecStart=/usr/local/bin/weston-gpu-start
Restart=always
RestartSec=3
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

echo "OK: weston.service 与 gpu-info 已更新"
ls -l $R/usr/local/bin/weston-gpu-start $R/usr/local/bin/gpu-info
