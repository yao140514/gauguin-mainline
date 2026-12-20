#!/bin/sh
F=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/debugfs.c
echo "=== 行号定位 ==="
grep -n "command_type\|start_address\|num_bytes\|read_buffer\|SDW_SLAVE_REG\|go" $F | head -30
echo
echo "=== 关键函数片段 ==="
sed -n '1,90p' $F
