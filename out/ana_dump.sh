#!/bin/sh
LOG=/tmp/ana.log
: > $LOG
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
RXM=/sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers

echo "=== current mixer state ===" >> $LOG
for c in 'RX HPH Mode' 'HPHL Switch' 'HPHR Switch' 'HPHL_RDAC Switch' 'HPHR_RDAC Switch' 'HPHL Volume' 'HPHR Volume' 'CLSH PA Switch' 'EAR_RDAC Switch' 'RDAC3_MUX'; do
	amixer -c 0 cget name="$c" >> $LOG 2>&1
done

echo "=== codec 30C0-30FF ===" >> $LOG
sed -n '/^30[cdef][0-9a-f]:/p' "$REG" >> $LOG 2>&1
echo "=== codec 3008-3025 ===" >> $LOG
sed -n '/^300[8-9a-f]:/p;/^301[0-9a-f]:/p;/^302[0-5]:/p' "$REG" >> $LOG 2>&1
echo "=== rxmacro 400-4FF ===" >> $LOG
sed -n '/^4[0-9a-f][0-9a-f]:/p' "$RXM" >> $LOG 2>&1

echo "=== dapm greps ===" >> $LOG
for d in /sys/kernel/debug/asoc/*/; do
	for w in $d*/dapm; do
		[ -f "$w" ] || continue
		grep -iE 'CLS_H_PORT|IN1_HPHL|IN2_HPHR|HPHL PGA|HPHR PGA|HPHL_RDAC|RX1|RX2' "$w" 2>/dev/null | sed "s|^|$(basename $(dirname $w)): |" >> $LOG
	done
done
echo "=== DONE ===" >> $LOG
