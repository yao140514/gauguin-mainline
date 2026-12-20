#!/bin/bash
# 检查 GPU/渲染栈现状与 USB 模式状态
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== USB role/vbus ==="
echo "role=$(cat /sys/class/usb_role/a600000.usb-role-switch/role 2>/dev/null) vbus=$(cat /sys/devices/platform/regulator-otg-vbus/state 2>/dev/null)"
ls /sys/bus/usb/devices/ 2>/dev/null | tr "\n" " "; echo
echo "=== DRM 设备 ==="
ls -la /dev/dri/ 2>/dev/null
for c in /sys/class/drm/card[0-9]; do echo "$c -> $(readlink -f $c/device)"; grep -E "DRIVER|PRODUCT" $c/device/uevent 2>/dev/null; done
echo "=== dmesg GPU ==="
dmesg | grep -iE "msm|adreno|gpu|dpu|kgsl|zap" | head -25
echo "=== Mesa dri 驱动 ==="
ls /usr/lib/aarch64-linux-gnu/dri/ 2>/dev/null | head -30
echo "=== 桌面进程 ==="
ps aux | grep -E "gnome|phosh|phoc|weston|Xorg|Xwayland|mutter" | grep -v grep | head -15
echo "=== mesa 包 ==="
dpkg -l 2>/dev/null | grep -iE "mesa|libgl|egl" | awk "{print \$2, \$3}" | head -15
echo "=== 渲染器检测 ==="
which glxinfo eglinfo 2>/dev/null
glxinfo -B 2>&1 | head -15
echo "=== 最近 journal 里的 llvmpipe/渲染错误 ==="
journalctl -b --no-pager 2>/dev/null | grep -iE "llvmpipe|swrast|freedreno|msm|glx|EGL" | tail -15
echo GPU_USB_CHECK_DONE
' 2>&1
echo "SCRIPT_RC=$?"
