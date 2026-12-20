#!/bin/sh
echo "=== regmap 目录 ==="
ls -1 /sys/kernel/debug/regmap/ 2>/dev/null
echo
echo "=== 开机时 wcd937x efuse/cal 日志 ==="
dmesg | grep -iE "efuse|wcd937x.*cal|wcd937x.*bias|wcd937x.*init" | head -20
echo
R=$(ls -d /sys/kernel/debug/regmap/*wcd* /sys/kernel/debug/regmap/*sdw* 2>/dev/null | head -1)
echo "regmap=$R"
if [ -n "$R" ] && [ -f "$R/registers" ]; then
  echo "=== 关键寄存器 ==="
  grep -iE "^ *0*30(08|09|0a|0b|a4) |^0*34(08|09|0d|0e|0f|4e|4f|50) " "$R/registers" | head -30
  echo "--- 原始前 40 行 ---"
  head -40 "$R/registers"
fi
