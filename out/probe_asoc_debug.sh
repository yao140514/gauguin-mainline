#!/bin/sh
D=/sys/kernel/debug/asoc
echo "=== asoc debug 结构 ==="
find $D -maxdepth 3 2>/dev/null | head -60
echo
echo "=== card 目录 ==="
ls -la "$D/Xiaomi Redmi Note 9 Pro 5G" 2>/dev/null | head -20
echo
echo "=== dapm 目录 ==="
ls "$D/Xiaomi Redmi Note 9 Pro 5G/dapm" 2>/dev/null | head -40
