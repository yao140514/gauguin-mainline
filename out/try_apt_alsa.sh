#!/bin/sh
# 检查 apt/网络并安装 alsa-utils
echo "=== whoami/os ==="
id -u
head -2 /etc/os-release
echo "=== network ==="
timeout 5 ping -c 1 -W 2 223.5.5.5 >/dev/null 2>&1 && echo PING_OK || echo PING_FAIL
echo "=== apt install alsa-utils ==="
timeout 120 apt-get install -y alsa-utils 2>&1 | tail -6
command -v amixer && command -v aplay || echo "STILL MISSING"
