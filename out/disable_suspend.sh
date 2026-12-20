#!/bin/sh
# 临时规避：禁止系统进入 s2idle 挂起（屏幕由 Phosh 正常熄灭即可，不会触发 DSI 挂起坏状态）
mkdir -p /etc/systemd/sleep.conf.d
if [ -f /etc/systemd/sleep.conf.d/no-suspend.conf ]; then
	cp -a /etc/systemd/sleep.conf.d/no-suspend.conf /etc/systemd/sleep.conf.d/no-suspend.conf.bak
fi
cat > /etc/systemd/sleep.conf.d/no-suspend.conf <<'EOF'
[Sleep]
AllowSuspend=no
AllowHibernation=no
AllowHybridSleep=no
AllowSuspendThenHibernate=no
EOF
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target 2>&1 | tail -6
systemctl daemon-reload
echo "=== verify ==="
cat /etc/systemd/sleep.conf.d/no-suspend.conf
systemctl is-enabled suspend.target 2>&1
