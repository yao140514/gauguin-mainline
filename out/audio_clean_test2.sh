#!/bin/sh
C="amixer -c 0 cset name"
echo "=== HPHL Switch=1（打开 SWR port1 ch0 / IN1_HPHL 通道）==="
$C='HPHL Switch' 1 2>&1 | tail -1
amixer -c 0 sget 'HPHL Switch' 2>/dev/null | tail -2

echo "=== 播放前关键寄存器 ==="
echo "slave DP1:"
grep -E "^ *(120|122|130|132)	" /sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers | sed 's/^/  /'
echo "master port1:"
grep -E "0x1124:" /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers

dmesg -c >/dev/null 2>&1
echo "=== 播放 8 秒 ==="
aplay -D hw:0,0 /tmp/t9.wav >/tmp/ap2.log 2>&1 &
AP=$!
sleep 2
echo "--- 播放中 slave DP1 ---"
grep -E "^ *(102|103|120|122|130|132)	" /sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers | sed 's/^/  /'
echo "--- 播放中 master port1 ---"
grep -E "0x1124:" /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
echo "--- 播放中 codec 关键寄存器 ---"
R=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
for a in 3008 3009 300a 300b 30a4 3450 3465; do grep -E "^$a:" $R | sed 's/^/  /'; done
wait $AP
echo "--- aplay ---"
cat /tmp/ap2.log
echo "=== dmesg（过滤噪音）==="
dmesg | grep -viE "novatek|ath10k|panel|dsi|dpu|wlan" | tail -12
