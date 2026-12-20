#!/bin/sh
dmesg | grep -E 'SWRTP|SWRPE|SWRCMP|SWR-FRAME|WCDHWP' | tail -25
echo "=== codec 346f/346c ==="
R=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
grep -E '^(3008|3009|3465|3466|346c|346f):' $R
echo DONE
