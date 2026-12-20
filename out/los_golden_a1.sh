#!/bin/bash
T=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/los_golden/trace_play1.txt
echo "=== total lines ==="
wc -l $T
echo "=== top regmap names ==="
sed -n 's/.*regmap_reg_write: \([^ ]*\) .*/\1/p' $T | sort | uniq -c | sort -rn | head -40
echo "=== lines mentioning wcd ==="
grep -c -i "wcd" $T
echo "=== lines mentioning macro ==="
grep -c -i "macro" $T
echo "=== lines mentioning swr/soundwire ==="
grep -c -iE "swr|soundwire|sdw" $T
echo "=== sample wcd lines ==="
grep -i "wcd" $T | head -10
echo "=== sample macro lines ==="
grep -i "macro" $T | head -10
echo "=== sample swr lines ==="
grep -iE "swr|soundwire|sdw" $T | head -10
echo === timestamps range ===
head -20 $T | grep -oE "\[[0-9]+\]\..*" | head -3
tail -5 $T
echo LOS_A1_DONE
