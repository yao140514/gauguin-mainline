#!/bin/sh
# 查看 SWR master debugfs/regmap 内容（播放时 vs 空闲）
echo "=== regmap entries ==="
ls /sys/kernel/debug/regmap/ | grep -iE "soundwire|swr|3210000|3230000|codec|rxmacro|audio" 
echo "=== soundwire debugfs: qualcomm-registers ==="
ls -l /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/
head -c 600 /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers 2>&1 | head -20
echo
echo "=== sdw slave registers file? ==="
ls -l /sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/
echo "=== try read slave registers (head) ==="
head -c 300 /sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers 2>&1 | head -10
echo "=== DONE ==="
