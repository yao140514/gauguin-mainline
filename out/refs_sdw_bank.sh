#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire
echo "=== bank refs in core ==="
grep -rn "bank_switch\|next_bank\|curr_bank" $K/*.c $K/*.h | head -50
echo "=== sdw_bank_switch impl ==="
awk '/int sdw_bank_switch/{f=1} f{print NR": "$0} f&&/^}/{exit}' $K/bus.c 2>/dev/null | head -80
awk '/int sdw_bank_switch/{f=1} f{print NR": "$0} f&&/^}/{exit}' $K/stream.c 2>/dev/null | head -80
echo REFS_SDW_BANK_DONE
