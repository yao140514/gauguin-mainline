#!/bin/bash
L=/home/yao14/gauguin/los24/techpack/audio
echo "=== where swr_slvdev_datapath_control ==="
grep -rn "swr_slvdev_datapath_control" $L --include=*.c --include=*.h | head -20
echo "=== definition ==="
F=$(grep -rln "swr_slvdev_datapath_control" $L --include=*.c | head -2)
for f in $F; do
  echo "--- file: $f"
  awk '/swr_slvdev_datapath_control/{c++} c&&/^[a-zA-Z].*\(/{f=1} f{print NR": "$0} f&&/^}/{exit}' $f | head -160
done
echo V_SLVDEV_DONE
