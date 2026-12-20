#!/bin/sh
dmesg -C >/dev/null 2>&1 || true
strace -f -tt -e trace=ioctl -o /tmp/arec.strace arecord -D hw:0,0 -f S16_LE -r 48000 -c 1 --buffer-size=96000 -d 1 /tmp/rec_s2.wav
echo "rc=$?"
echo "=== strace tail ==="
tail -50 /tmp/arec.strace
echo "=== ioctl errors ==="
grep -n '= -1' /tmp/arec.strace | tail -20
echo "=== dmesg ==="
dmesg | tail -35
echo DONE
