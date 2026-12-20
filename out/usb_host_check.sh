#!/bin/bash
# USB host 现状检查
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== UDC / gadget ==="
ls /sys/class/udc/ 2>/dev/null
ls /sys/bus/platform/devices/ 2>/dev/null | grep -iE "usb|dwc|eud" | head -12
echo "=== usb-host.sh ==="
cat /usr/local/sbin/usb-host.sh 2>/dev/null
echo "=== lsusb ==="
which lsusb 2>/dev/null; lsusb 2>&1 | head -10
echo "=== /sys/bus/usb/devices ==="
ls /sys/bus/usb/devices/ 2>/dev/null | head -20
echo "=== dmesg usb 尾部 ==="
dmesg | grep -iE "usb|dwc3|xhci" | tail -25
echo "=== 块设备 ==="
lsblk -o NAME,SIZE,TYPE,TRAN,LABEL 2>/dev/null | head -25
echo "=== otg vbus ==="
cat /sys/devices/platform/regulator-otg-vbus/state 2>/dev/null
echo "=== 当前 usb 角色模式 ==="
for d in /sys/bus/platform/devices/*; do
  n=$(basename $d)
  case "$n" in *usb*|*dwc3*)
    for f in mode dr_mode role; do [ -e "$d/$f" ] && echo "$n/$f=$(cat $d/$f)"; done ;;
  esac
done
echo USB_CHECK_DONE
' 2>&1
echo "SCRIPT_RC=$?"
