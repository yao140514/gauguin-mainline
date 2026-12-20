#!/bin/sh
TM=/sys/kernel/debug/regmap/3220000.txmacro-tx_macro/registers
MS=/sys/kernel/debug/soundwire/master-3-0/qualcomm-sdw/qualcomm-registers
SL=/sys/kernel/debug/soundwire/master-3-0/sdw:3:0:0217:010a:00:3/registers
dmesg -C >/dev/null 2>&1 || true
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=64000 -d 1 /tmp/rec_live.wav >/tmp/arec_live.log 2>&1 &
P=$!
sleep 0.15
echo "=== master port3/4 ==="
grep -E '^0x1(3|4)2[0-9a-f]:' "$MS"
echo "=== slave DP2 ==="
sed -n '/^DP2$/,/^DP3$/p' "$SL"
echo "=== txmacro regs ==="
grep -v '^ *$' "$TM" | head -100
wait $P
echo "--- arecord ---"
cat /tmp/arec_live.log
echo "--- dmesg ---"
dmesg | tail -25
echo DONE
