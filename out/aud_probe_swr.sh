#!/bin/sh
# 检查 soundwire debugfs / regmap / devmem 可用性及 SWR master 目录内容
echo "=== soundwire debugfs ==="
find /sys/kernel/debug/soundwire -maxdepth 3 2>/dev/null | head -40
echo "=== regmap debugfs? ==="
ls /sys/kernel/debug/ | grep -iE "regmap|soundwire|asoc|clk|qcom" 
ls -l /dev/mem 2>&1
echo "=== regmap dirs ==="
ls /sys/kernel/debug/regmap/ 2>&1 | head -20
echo "=== master-2-0 contents ==="
ls -l /sys/kernel/debug/soundwire/master-2-0/ /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/ 2>&1 | head -30
echo "=== master-3-0 ==="
ls -l /sys/kernel/debug/soundwire/master-3-0/ 2>&1 | head
echo "=== DONE ==="
