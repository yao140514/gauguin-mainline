#!/bin/bash
V=/home/yao14/gauguin/los24/techpack/audio/asoc/codecs/wcd-clsh.c
K=/home/yao14/gauguin/linux-7.3.7
echo "=== vendor wcd-clsh.c 470-800 ==="
sed -n '470,800p' $V
echo "=== vendor wcd-clsh.c tail ==="
wc -l $V
echo "=== mainline wcd-clsh-v2.h states ==="
sed -n '1,60p' $K/sound/soc/codecs/wcd-clsh-v2.h
echo VENDOR_CLSH3_DONE
