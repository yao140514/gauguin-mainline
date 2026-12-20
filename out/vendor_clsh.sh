#!/bin/bash
V=/home/yao14/gauguin/los24/techpack/audio
echo "=== vendor files ==="
ls $V/asoc/codecs/ | head -30
echo "=== grep CLASSH_MODE_2 / CLASSH_MODE_3 / FLYBACK_VNEGDAC_CTRL_2 in vendor clsh/codec ==="
grep -rn "CLASSH_MODE_2\|CLASSH_MODE_3\|FLYBACK_VNEGDAC_CTRL_2" $V/asoc/codecs/wcd-clsh.c $V/asoc/codecs/wcd937x/wcd937x.c 2>/dev/null | head -40
echo "=== all files containing CLASSH_MODE_2 ==="
grep -rln "CLASSH_MODE_2" $V/asoc/codecs/ 2>/dev/null | head -10
echo "=== vendor wcd-clsh.c list ==="
ls -la $V/asoc/codecs/wcd-clsh.c 2>/dev/null
echo "=== vendor wcd-clsh.c grep v3 funcs ==="
grep -n "wcd_clsh_v3\|force_iq\|set_iq\|CLASSH_MODE" $V/asoc/codecs/wcd-clsh.c 2>/dev/null | head -40
echo VENDOR_CLSH_DONE
