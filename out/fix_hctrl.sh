#!/bin/sh
echo "=== read base ==="
devmem 0x3210000 32
echo "=== read HCTRL before ==="
echo -n "b0 0x1134: "; devmem 0x3211134 32
echo -n "b1 0x1174: "; devmem 0x3211174 32
echo -n "b0 portctrl: "; devmem 0x3211124 32
echo -n "b1 portctrl: "; devmem 0x3211164 32

echo "=== write hstart=3 hstop=6 ==="
devmem 0x3211134 32 0x63
devmem 0x3211174 32 0x63
echo -n "b0 0x1134 now: "; devmem 0x3211134 32
echo -n "b1 0x1174 now: "; devmem 0x3211174 32

echo "=== also enable ch in bank1 portctrl ==="
devmem 0x3211164 32 0x3000003
devmem 0x3211168 32 0x1
echo -n "b1 portctrl now: "; devmem 0x3211164 32
echo -n "b1 0x1168 now: "; devmem 0x3211168 32

echo "=== play ==="
aplay -D hw:0,0 /tmp/hp.wav >/tmp/ap3.log 2>&1 &
APPID=$!
sleep 3
echo -n "playing b0 HCTRL: "; devmem 0x3211134 32
echo -n "playing b1 HCTRL: "; devmem 0x3211174 32
echo -n "playing b0 portctrl: "; devmem 0x3211124 32
sleep 10
wait $APPID
echo "aplay rc=$?"
cat /tmp/ap3.log
