#!/bin/sh
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
echo "=== efuse & bias ==="
grep -E '^(34c0|34c1|30bf|3009|3008|30d3|30d6|30dd|3001):' "$REG"
echo "=== misc codec ==="
grep -E '^(30b7|3082|3083|3084|30a4|30d1|344e|3465|3466):' "$REG"
echo "=== dapm states ==="
grep -hE 'HPHL|HPHR|RX1|RX2|CLS|RDAC|EAR' /sys/kernel/debug/asoc/*/dapm/* 2>/dev/null | head -30
