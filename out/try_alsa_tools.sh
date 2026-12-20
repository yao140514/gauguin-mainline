#!/bin/sh
# 检查包管理器/网络，尝试获取 alsa-utils 工具
echo "=== os ==="
cat /etc/os-release 2>/dev/null | head -3
echo "=== apk ==="
command -v apk || echo no-apk
echo "=== network ==="
timeout 5 ping -c 1 -W 2 223.5.5.5 >/dev/null 2>&1 && echo PING_OK || echo PING_FAIL
echo "=== try apk add alsa-utils ==="
timeout 60 apk add alsa-utils 2>&1 | tail -5
command -v amixer && command -v aplay
