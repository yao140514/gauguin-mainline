#!/bin/bash
R="/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers"
echo "=== regmap head ==="
head -5 "$R"
echo "=== analog/digital key regs ==="
for a in 0x3008 0x3009 0x300a 0x3400 0x3401 0x3402 0x340d 0x340e 0x340f 0x3410 0x3411 0x3412 0x3413 0x3414 0x3415 0x3416; do
  grep -i "^$a:" "$R"
done
echo "=== HPH/EAR regs ==="
for a in 0x30d3 0x30d6 0x30df 0x30e0 0x30d9 0x30da; do
  grep -i "^$a:" "$R"
done
echo "=== count ==="
wc -l "$R"
