#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== mainline wcd-clsh-v2.c 119-246 ==="
sed -n '119,246p' $K/sound/soc/codecs/wcd-clsh-v2.c
echo "=== mainline wcd-clsh-v2.c 452-490 (v3 flyback_ctrl/set_flyback_current) ==="
sed -n '452,492p' $K/sound/soc/codecs/wcd-clsh-v2.c
echo REFS_CLSH3_DONE
