#!/bin/sh
echo "=== regmap dirs ==="
ls /sys/kernel/debug/regmap/ 2>/dev/null
echo "=== top debugfs ==="
ls /sys/kernel/debug/ 2>/dev/null | head -40
echo "=== asoc dais ==="
ls /sys/kernel/debug/asoc/dais 2>/dev/null | head -30
echo "=== asoc components ==="
ls /sys/kernel/debug/asoc/components 2>/dev/null | head -40
echo DONE
