#!/bin/sh
MS=/sys/kernel/debug/soundwire/master-3-0/qualcomm-sdw/qualcomm-registers
SL=/sys/kernel/debug/soundwire/master-3-0/sdw:3:0:0217:010a:00:3/registers
dmesg -C >/dev/null 2>&1 || true
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=96000 -d 1 /tmp/rec_p.wav >/tmp/arec_p.log 2>&1 &
P=$!
echo "start=$(cut -d' ' -f1 /proc/uptime)"
i=1
while [ $i -le 60 ]; do
	T=$(cut -d' ' -f1 /proc/uptime)
	M=$(grep -E '^0x1324:' "$MS" | tr -d '\n')
	S=$(grep -E '^(220|230)[[:space:]]' "$SL" | tr '\n' ' ' | tr -d '\t')
	echo "$T $M $S"
	i=$((i+1))
	sleep 0.02
done
wait $P
echo "--- arecord ---"
cat /tmp/arec_p.log
echo "--- dmesg ---"
dmesg | grep -E 'SWRPE|SWRTP port=3|underflow|clash|WCDHWP' | head -40
echo DONE
