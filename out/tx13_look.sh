#!/bin/sh
echo "=== FRAME_CTRL / BUS_CTRL / CFG / STATUS (idle vs during) ==="
for a in 0x101c 0x105c 0x1044 0x1048 0x104c 0x1050 0x1054 0x1154 0x1150; do
  printf "%s: idle=%s during=%s\n" "$a" "$(grep "^$a:" /tmp/swr2_regs_idle.txt | awk '{print $2}')" "$(grep "^$a:" /tmp/swr2_regs_during.txt | awk '{print $2}')"
done
echo "=== during: 0x1000-0x10a0 ==="
grep -E "^0x10[0-9a-f]{2}:" /tmp/swr2_regs_during.txt | head -30
echo TX13_DONE
