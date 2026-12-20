#!/bin/sh
echo "=== master during: lines with 0x11.. ==="
grep -E "11[0-3][0-9a-f]:" /tmp/swr2_regs_during.txt | head -30
echo "=== master during: HCTRL/PORT_CTRL ==="
grep -E "(1224|1234|1264|1274):" /tmp/swr2_regs_during.txt
echo "=== slave during lines 195-240 ==="
sed -n '195,240p' /tmp/slv_during.txt
echo TX12_DONE
