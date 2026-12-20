#!/bin/bash
ssh -o BatchMode=yes root@192.168.0.49 'ip route; echo ---; nmcli -t -f NAME,DEVICE con show --active; echo ---; ls /sys/class/usb_role/ 2>/dev/null; cat /sys/class/usb_role/*/role 2>/dev/null; echo ---; grep -iE "vbus|otg|boost" /sys/kernel/debug/regulator/regulator_summary | head -10'
