#!/bin/sh
F=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
echo "--- head 12 ---"
head -12 "$F"
echo "--- 含 120 的行 ---"
grep -n "120" "$F" | head -5
echo "--- 总行数 ---"
wc -l "$F"
echo "--- master 子目录 ---"
ls -l /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/
