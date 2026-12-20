#!/bin/bash
# 切换 USB host 模式并验证 host 控制器是否起来
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== role switch 节点 ==="
ls -la /sys/class/usb_role/ 2>/dev/null
echo "role=$(cat /sys/class/usb_role/a600000.usb-role-switch/role 2>/dev/null)"
echo "vbus=$(cat /sys/devices/platform/regulator-otg-vbus/state 2>/dev/null)"
echo "=== 切 host ==="
/usr/local/sbin/usb-host.sh on
sleep 2
echo "role=$(cat /sys/class/usb_role/a600000.usb-role-switch/role 2>/dev/null)"
echo "vbus=$(cat /sys/devices/platform/regulator-otg-vbus/state 2>/dev/null)"
echo "=== dmesg 尾部 ==="
dmesg | tail -12
echo "=== xhci/dwc3 相关 ==="
dmesg | grep -iE "xhci|dwc3|host" | tail -15
echo "=== usb 设备列表 ==="
ls /sys/bus/usb/devices/ 2>/dev/null | head -20
echo USB_ON_DONE
' 2>&1
echo "SCRIPT_RC=$?"
