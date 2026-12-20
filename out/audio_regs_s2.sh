#!/bin/bash
R="/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers"
echo "=== all regs 3000-30ff (analog) ==="
grep -iE "^30[0-9a-f][0-9a-f]:" "$R"
echo "=== digital 3400-3450 ==="
grep -iE "^34[0-9a-f][0-9a-f]:" "$R"
