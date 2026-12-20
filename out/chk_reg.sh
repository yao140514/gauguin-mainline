#!/bin/sh
echo "=== regulators L11/L14/BOB ==="
grep -iE 'l11a|l14a|bob|vreg_l18a' /sys/kernel/debug/regulator/regulator_summary | head -20
echo "=== wcd supply consumers ==="
grep -iE 'wcd|audio|codec|sdw' /sys/kernel/debug/regulator/regulator_summary | head -20
echo "=== codec intr regs ==="
R=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
grep -E '^(346[0-9a-f]):' $R
echo DONE
