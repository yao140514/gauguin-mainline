#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== wcd-clsh-v2.c 1-118 ==="
sed -n '1,118p' $K/sound/soc/codecs/wcd-clsh-v2.c
echo "=== wcd-clsh-v2.c 890-960 (alloc/free) ==="
sed -n '890,970p' $K/sound/soc/codecs/wcd-clsh-v2.c
echo "=== get_state callers ==="
grep -rn "wcd_clsh_ctrl_get_state" $K/sound/soc/codecs/ | grep -v "\.o:" | head -20
echo "=== ctrl->state refs in clsh-v2.c ==="
grep -n "ctrl->state\|->mode" $K/sound/soc/codecs/wcd-clsh-v2.c | head -30
echo REFS_CTRL_STRUCT_DONE
