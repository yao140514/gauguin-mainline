#!/bin/bash
# GPU 渲染深度检查：升频统计、Xwayland、应用软件
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== GPU trans_stat（频率转换统计）==="
cat /sys/class/devfreq/3d00000.gpu/trans_stat 2>/dev/null | head -20
echo "=== GPU load ==="
cat /sys/class/devfreq/3d00000.gpu/load 2>/dev/null
echo "=== xwayland/浏览器 ==="
ps aux | grep -iE "xwayland|firefox|chrom|epiphany|webbrowser" | grep -v grep | head
echo "=== 已安装应用（前 30）==="
ls /usr/share/applications/ 2>/dev/null | head -30
echo "=== wayland/egl 工具 ==="
which wayland-info weston-info eglinfo glxinfo 2>/dev/null
echo "=== DRM 连接器/modes ==="
ls /sys/class/drm/ 2>/dev/null
cat /sys/class/drm/card1-*/modes 2>/dev/null | head -4
echo "=== dmesg 显示尾部 ==="
dmesg | grep -iE "dsi|drm|vblank|display" | tail -12
echo GPU_MORE_DONE
' 2>&1
echo "SCRIPT_RC=$?"
