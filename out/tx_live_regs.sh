#!/bin/sh
R=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
S=/sys/kernel/debug/soundwire/master-3-0/sdw:3:0:0217:010a:00:3/registers
M=/sys/kernel/debug/soundwire/master-3-0/qualcomm-sdw/qualcomm-registers
arecord -D hw:0,0 -f S16_LE -r 48000 -c 1 --buffer-size=32000 -d 1 /tmp/rec_e.wav >/tmp/arec_e.log 2>&1 &
P=$!
sleep 0.15
echo "--- codec regs during record ---"
for a in 3008 3009 30d3 30d6 344e 3465 3466; do grep -i "^$a:" "$R"; done
echo "--- slave DP2 regs (220..238) ---"
sed -n '/^DP2$/,/^DP3$/p' "$S" | grep -E '^(220|222|224|226|230|232|234|236)[[:space:]]'
echo "--- master port2 regs ---"
grep -E '^0x1(1|2)2[0-9a-f]:' "$M"
wait $P
echo "--- arecord ---"
cat /tmp/arec_e.log
echo DONE
