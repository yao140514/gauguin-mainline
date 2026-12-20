#!/bin/bash
L=/home/yao14/gauguin/los24
echo "=== locate rx_frame_params_default ==="
grep -rn "rx_frame_params_default" $L/techpack $L/arch 2>/dev/null | head -10
F=$(grep -rl "rx_frame_params_default" $L/techpack 2>/dev/null | head -3)
echo "FILES: $F"
for f in $F; do
  echo "--- $f"
  grep -n "rx_frame_params_default" -A 40 $f | head -60
done
echo REFS_PACKMODE4_DONE
