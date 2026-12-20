#!/bin/bash
# 试：打开 CLSH PA Switch（SWR port2 CLSH 通道）+ 保持耳机路径，播 6s
amixer -c 0 cset name='CLSH PA Switch' 1 2>&1 | tail -2
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_HIFI' 2>&1 | tail -1
amixer -c 0 cget name='CLSH PA Switch' | grep -oE 'values=.*'
echo "=== play 6s (HPH + CLSH port) ==="
aplay -D hw:0,0 /tmp/t6.wav >/tmp/ap_clsh.log 2>&1 &
AP=$!
sleep 1.2
MR=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
echo "=== master port1/2 ctrl ==="
grep -iE "^(0x)?1(124|164|224|264):" "$MR"
SR=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
echo "=== slave DP1/DP2 channel en bank0 ==="
sed -n '/^DP1$/,/^DP3$/p' "$SR" | grep -E "^ *(120|122|128|220|222|228) "
wait $AP
cat /tmp/ap_clsh.log
dmesg | tail -4
