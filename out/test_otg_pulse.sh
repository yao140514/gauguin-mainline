#!/bin/sh
# 短脉冲测试 OTG 5V（1.5 秒后关闭），观察寄存器状态与内核日志
D=/sys/devices/platform/regulator-otg-vbus/state
R=/sys/class/regulator/regulator.37

echo "before: otg=$(cat $D) vbus_state=$(cat $R/state) use=$(grep usb_vbus /sys/kernel/debug/regulator/regulator_summary 2>/dev/null | awk '{print $4}')"
echo 1 > $D
sleep 1
echo "during: otg=$(cat $D) vbus_state=$(cat $R/state)"
grep usb_vbus /sys/kernel/debug/regulator/regulator_summary 2>/dev/null
sleep 0.5
echo 0 > $D
sleep 0.5
echo "after:  otg=$(cat $D) vbus_state=$(cat $R/state)"
echo "--- dmesg tail ---"
dmesg | tail -8 | grep -viE "crash|remoteproc|PDM"
