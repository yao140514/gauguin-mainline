#!/bin/bash
L=/home/yao14/gauguin/los24/techpack/audio
echo "=== WCD_BOLERO_EVT_RX_MUTE refs ==="
grep -rn "WCD_BOLERO_EVT_RX_MUTE" $L --include=*.c --include=*.h | head -30
echo "=== update_wcd_event implementations ==="
grep -rn "update_wcd_event" $L --include=*.c --include=*.h | head -30
echo V_RXMUTE_DONE
