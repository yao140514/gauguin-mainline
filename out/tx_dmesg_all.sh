#!/bin/sh
dmesg -C >/dev/null 2>&1 || true
arecord -D hw:0,0 -f S16_LE -r 48000 -c 1 --buffer-size=32000 -d 1 /tmp/rec_f.wav >/tmp/arec_f.log 2>&1
echo "rc=$?"
cat /tmp/arec_f.log
echo "=== full dmesg since clear ==="
dmesg
echo DONE
