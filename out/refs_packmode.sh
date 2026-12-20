#!/bin/bash
L=/home/yao14/gauguin/los24/techpack/audio
D=/home/yao14/gauguin/tmp/lagoon-audio-overlay.dtsi
echo "=== block packing in vendor code ==="
grep -rn "block-packing\|block_packing\|blk_pack\|block_pack_mode\|BLOCK_CONTROL_3\|block_ctrl3" $L --include=*.c --include=*.h | head -40
echo "=== in lagoon-audio-overlay.dtsi ==="
grep -n "pack\|swr1\|ports-\|mipi-sdw" $D | head -60
echo "=== mainline dtsi swr1 node (grep) ==="
grep -n "pack\|swr1\|swr1:" /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm6350.dtsi | head -30
echo REFS_PACKMODE_DONE
