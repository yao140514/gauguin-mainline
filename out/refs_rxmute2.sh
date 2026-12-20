#!/bin/bash
V=/home/yao14/gauguin/los24/techpack/audio
echo "=== files containing BOLERO_MACRO_EVT_RX_MUTE ==="
grep -rn "BOLERO_MACRO_EVT_RX_MUTE" $V/asoc/codecs/ 2>/dev/null | head -12
echo "=== handler in lpass-rx-macro.c ==="
grep -n "RX_MUTE\|event_handler\|macro_event_handler\|BOLERO_MACRO_EVT" $V/asoc/codecs/lpass-rx-macro.c | head -30
echo "=== context around case ==="
grep -n "BOLERO_MACRO_EVT_RX_MUTE" -A 30 $V/asoc/codecs/lpass-rx-macro.c 2>/dev/null | head -60
echo REFS_RXMUTE2_DONE
