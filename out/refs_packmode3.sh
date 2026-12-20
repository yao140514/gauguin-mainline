#!/bin/bash
L=/home/yao14/gauguin/los24/techpack/audio
echo "=== grep mipi-sdw in techpack ==="
grep -rn "mipi-sdw" $L --include=*.c --include=*.h | head -20
echo "=== grep packing_mode in techpack ==="
grep -rn "packing_mode\|pack_mode" $L/soc/*.c $L/include/soc/*.h | head -30
echo "=== swrm parse port config (around bp_mode) ==="
grep -n "bp_mode" $L/soc/swr-mstr-ctrl.c | head -20
echo REFS_PACKMODE3_DONE
