#!/bin/bash
D=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "=== gpio12/47/60/72/73/74 usage ==="
grep -n 'tlmm 12 \|tlmm 47 \|tlmm 60 \|tlmm 72 \|tlmm 73 \|tlmm 74 \|gpio12\|gpio47' "$D" | head -20
echo "=== &tlmm blocks ==="
grep -n -A14 '^&tlmm' "$D" | head -80
echo "=== tail ==="
tail -n 20 "$D"
echo "=== wc ==="
wc -l "$D"
echo "=== i2c7 refs already? ==="
grep -n 'i2c7\|cs35l41\|TERTIARY_MI2S\|mi2s2\|mi2s_2' "$D" | head -20
echo "=== done ==="
