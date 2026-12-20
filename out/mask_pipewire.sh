#!/bin/sh
# 在 rootfs 里 mask 用户态音频服务（pipewire/wireplumber），保留可恢复
echo "=== before ==="
ps aux | grep -E '[p]ipewire|[w]ireplumber' | head -5
ls /etc/systemd/user/ 2>/dev/null | head
mkdir -p /etc/systemd/user
for u in wireplumber.service pipewire.service pipewire.socket pipewire-pulse.service pipewire-pulse.socket; do
	if [ ! -e /etc/systemd/user/$u ]; then
		ln -sf /dev/null /etc/systemd/user/$u
		echo "masked $u"
	fi
done
echo "=== after ==="
ls -la /etc/systemd/user/ | head -10
