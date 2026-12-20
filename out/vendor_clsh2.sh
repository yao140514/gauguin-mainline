#!/bin/bash
V=/home/yao14/gauguin/los24/techpack/audio/asoc/codecs/wcd-clsh.c
echo "=== vendor wcd-clsh.c 140-260 ==="
sed -n '140,260p' $V
echo "=== grep hex literals ==="
grep -niE "0x3a|0x1c|0xf0|0x3A|0x1C|0xF0" $V | head -30
echo "=== vendor wcd-clsh.c 300-470 ==="
sed -n '300,470p' $V
echo VENDOR_CLSH2_DONE
