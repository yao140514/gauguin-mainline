#!/bin/sh
MS=/sys/kernel/debug/soundwire/master-3-0/qualcomm-sdw/qualcomm-registers
SL=/sys/kernel/debug/soundwire/master-3-0/sdw:3:0:0217:010a:00:3/registers
dmesg -C >/dev/null 2>&1 || true
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=96000 -d 1 /tmp/rec_p.wav >/tmp/arec_p.log 2>&1 &
P=$!
i=1
while [ $i -le 40 ]; do
	M=$(grep -E '^0x1324:' "$MS" | tr -d '\n')
	S=$(sed -n '/^Bank0$/,/^Bank1$/p' "$SL" | tr '\n' ' ' | sed 's/  */ /g')
	B=$(sed -n '/^Bank1$/,/^DP3$/p' "$SL" | tr '\n' ' ' | sed 's/  */ /g')
	echo "t$i $M | B0: $S"
	echo "    $M | B1: $B"
	i=$((i+1))
done
wait $P
echo "--- arecord ---"
cat /tmp/arec_p.log
echo DONE
