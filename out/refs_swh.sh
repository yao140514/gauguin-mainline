#!/bin/bash
L=/home/yao14/gauguin/los24
echo "=== hphl-swh / gnd-swh parsing ==="
grep -rn "hphl-swh\|hphl_swh\|gnd-swh\|gnd_swh" $L/techpack --include=*.c --include=*.h | head -30
echo "=== mainline wcd937x/mbhc swh ==="
grep -rn "swh\|SWITCH\|switch" /home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c /home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd-mbhc-v2.c 2>/dev/null | head -20
echo REFS_SWH_DONE
