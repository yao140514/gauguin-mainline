#!/bin/sh
# USB 模式切换：on = 主机模式(U盘/键鼠) + 输出5V；off = 设备模式(串口/RNDIS)
RS=/sys/class/usb_role/a600000.usb-role-switch/role
VB=/sys/devices/platform/regulator-otg-vbus/state

case "$1" in
on)
	echo host > "$RS" 2>/dev/null || { echo "切 host 失败"; exit 1; }
	echo 1 > "$VB" 2>/dev/null || { echo "开 5V 失败"; exit 1; }
	echo "USB host 模式已开启（5V 输出）"
	;;
off)
	echo 0 > "$VB" 2>/dev/null
	echo device > "$RS" 2>/dev/null
	echo "USB 已切回设备模式（串口/RNDIS 可用）"
	;;
*)
	echo "用法: $0 on|off"
	echo "  on  -> 主机模式，接 U 盘/键盘鼠标（输出 5V）"
	echo "  off -> 设备模式，USB 串口和网络生效"
	exit 1
	;;
esac
