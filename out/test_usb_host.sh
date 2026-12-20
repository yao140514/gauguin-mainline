#!/bin/sh
# 切 USB host 模式并开 OTG 5V，检查 U 盘枚举
RS=/sys/class/usb_role/a600000.usb-role-switch/role
VB=/sys/devices/platform/regulator-otg-vbus/state
BUS=/sys/bus/usb/devices

echo "== before: role=$(cat $RS) vbus=$(cat $VB) =="

echo host > $RS
echo 1 > $VB
sleep 3

echo "== after:  role=$(cat $RS) vbus=$(cat $VB) =="
echo "--- USB 设备 ---"
for d in $BUS/*; do
	[ -f "$d/idVendor" ] || continue
	echo "$(basename $d): $(cat $d/idVendor 2>/dev/null):$(cat $d/idProduct 2>/dev/null) $(cat $d/manufacturer 2>/dev/null) $(cat $d/product 2>/dev/null)"
done
echo "--- 块设备 ---"
lsblk -o NAME,SIZE,FSTYPE,LABEL | grep -E "sd[a-z]$|sd[a-z][0-9]|mmcblk"
echo "--- dmesg usb ---"
dmesg | tail -20 | grep -iE "usb|xhci|scsi|sd " | tail -10
