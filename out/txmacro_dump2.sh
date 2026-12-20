#!/bin/sh
TM=/sys/kernel/debug/regmap/3220000.txmacro-tx_macro/registers
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=96000 -d 1 /tmp/rec_y.wav >/tmp/arec_y.log 2>&1 &
P=$!
sleep 0.10
echo "=== txmacro 000-1a0 during record ==="
head -110 "$TM"
wait $P
echo "--- arecord ---"
cat /tmp/arec_y.log
echo DONE
