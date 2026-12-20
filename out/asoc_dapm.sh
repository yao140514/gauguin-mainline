#!/bin/sh
echo "=== asoc tree ==="
ls /sys/kernel/debug/asoc/
for d in /sys/kernel/debug/asoc/*/dapm; do
	echo "=== dapm dir: $d ==="
	for f in "$d"/*; do
		v=$(cat "$f" 2>/dev/null)
		b=$(basename "$f")
		case "$b" in
		*ADC*|*adc*|*MIC*|*mic*|*TX*|*tx*|*DEC*|*dec*|*BIAS*|*bias*|*INP*|*inp*|*SWR*|*swr*|*AMIC*|*amic*)
			echo "$b = $v"
			;;
		esac
	done
done
echo "=== wcd937x regmap key regs ==="
R=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
for a in 3008 3009 30d3 30d6 344e 3465 3466; do
	grep -i "^$a:" "$R"
done
echo DONE
