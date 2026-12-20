#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
T=$WS/out/los_golden/trace_play1.txt
echo "=== WCD9370 writes (LOS golden) ==="
grep "wcd937x-slave" $T | sed -E 's/^.*regmap_reg_write: wcd937x-slave\.a01170223 reg=([0-9a-f]+) val=([0-9a-f]+).*/\1 \2/' | tee $WS/out/los_golden_wcd.txt | nl
echo "=== bolero-cdc writes (LOS golden) ==="
grep "bolero-cdc" $T | sed -E 's/^.*regmap_reg_write: .*bolero-cdc reg=([0-9a-f]+) val=([0-9a-f]+).*/\1 \2/' | tee $WS/out/los_golden_bolero.txt | nl
echo LOS_A2_DONE
