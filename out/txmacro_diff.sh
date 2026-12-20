#!/bin/sh
TM=/sys/kernel/debug/regmap/3220000.txmacro-tx_macro/registers
MS=/sys/kernel/debug/soundwire/master-3-0/qualcomm-sdw/qualcomm-registers
dmesg -C >/dev/null 2>&1 || true
cat "$TM" > /tmp/tm_idle.txt
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=96000 -d 1 /tmp/rec_x.wav >/tmp/arec_x.log 2>&1 &
P=$!
sleep 0.12 2>/dev/null || true
echo "=== master port1 ==="
grep -E '^0x1(0|1)2[0-9a-f]:' "$MS"
cat "$TM" > /tmp/tm_rec.txt
wait $P
echo "=== txmacro diff (idle vs recording) ==="
diff /tmp/tm_idle.txt /tmp/tm_rec.txt
echo "=== arecord ==="
cat /tmp/arec_x.log
echo DONE
