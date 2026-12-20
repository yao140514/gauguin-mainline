#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== reg names ==="
grep -nE "#define WCD937X_[A-Z0-9_]+[[:space:]]+0x(3098|3099|30A8|30AF|30BF|30D1|3138|313A|30A4|344E|30D3|30D6)\b" $K/sound/soc/codecs/wcd937x.h
echo "=== wcd-clsh-v2.c function list ==="
grep -nE "^(static )?(void|int) wcd_clsh|^static .*wcd_clsh" $K/sound/soc/codecs/wcd-clsh-v2.c | head -40
echo "=== set_state impl ==="
awk '/^void wcd_clsh_ctrl_set_state/,/^}/' $K/sound/soc/codecs/wcd-clsh-v2.c | head -140
echo "=== lines around wcd_clsh_ctrl_set_state full ==="
grep -n "wcd_clsh_ctrl_set_state" $K/sound/soc/codecs/wcd-clsh-v2.c
echo REFS_CLSH_DONE
