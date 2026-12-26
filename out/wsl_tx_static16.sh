#!/bin/bash
A=/home/yao14/gauguin/ack/android_kernel_xiaomi_gauguin-lineage-24.0
echo "=== vendor swrm headers ==="
find $A -name "swrm_registers.h" -o -name "swr-mstr-ctrl.c" -o -name "swrm-wakeup.c" 2>/dev/null | head -8
H=$(find $A -name "swrm_registers.h" | head -1)
C=$(find $A -name "swr-mstr-ctrl.c" | head -1)
echo "H=$H"; echo "C=$C"
echo "=== 0x1100 / HCTRL in header ==="
grep -n "0x1100\|HCTRL\|0x1124\|0x1134" "$H" 2>/dev/null | head -15
echo "=== vendor HCTRL writes in ctrl ==="
grep -n "HCTRL\|hstart\|hstop\|HSTART" "$C" 2>/dev/null | head -25
echo "=== vendor bit9 / read_en_valid ==="
grep -rn "READ_EN_RD_VALID\|RD_VALID\|read_en_valid\|MISMATCH" "$C" $(dirname "$C")/*.h 2>/dev/null | head -10
echo "=== done ==="
