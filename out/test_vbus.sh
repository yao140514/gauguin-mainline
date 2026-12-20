#!/bin/sh
# 测试 usb_vbus（PM7250B SMB5 OTG 升压）
R=$(grep -l usb_vbus /sys/class/regulator/*/name 2>/dev/null | head -1)
R=$(dirname "$R")
echo "regulator dir: $R"
echo -n "name: "; cat "$R/name"
echo -n "state: "; cat "$R/state"
echo -n "microvolts: "; cat "$R/microvolts" 2>/dev/null
echo -n "max_microamps: "; cat "$R/max_microamps" 2>/dev/null
echo "--- enabling ---"
echo 1 > "$R/state"
sleep 1
echo -n "state after enable: "; cat "$R/state"
echo "--- regulator_summary ---"
grep -i vbus /sys/kernel/debug/regulator/regulator_summary 2>/dev/null
