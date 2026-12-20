#!/bin/sh
F="/mnt/c/Users/yao14/AppData/Roaming/Trae CN/ModularData/ai-agent/command-execution/eac7141472e63ef6582be1eee82508d6/output.log"
echo "=== rxmacro 组件内的 widget 状态（只看 Off 的） ==="
grep -E "^  .*3200000\.rxmacro" "$F" | grep "Off" | head -40
echo
echo "=== 关键链路 widget ==="
grep -E "RX AIF1 PB|RX INT0_1 MIX1|RX INT1_1 MIX1|RX INT0 SEC MIX|RX INT0 MIX2|RX INT1 MIX2|RX0_|RX_MIX0" "$F" | head -40
