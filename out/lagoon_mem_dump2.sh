#!/bin/bash
D=/home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom
echo "=== lagoon.dts ==="; cat $D/lagoon.dts
echo "=== gauguin overlay ==="; cat $D/gauguin-sm6350-overlay.dts
echo "=== files ==="
ls $D | grep -iE 'lagoon|gauguin|sm6350' | head -40
echo "=== grep reserved-memory files ==="
grep -ln "reserved-memory" $D/lagoon*.dtsi $D/lagoon*.dts 2>/dev/null | head -10
echo "=== find lagoon reserved-memory content (first match) ==="
F=$(grep -ln "reserved-memory" $D/lagoon*.dtsi 2>/dev/null | head -1)
echo "F=$F"
if [ -n "$F" ]; then L=$(grep -n "reserved-memory" $F | head -1 | cut -d: -f1); echo "LINE=$L"; sed -n "${L},$((L+200))p" $F; fi
echo LAGOON_MEM_DUMP2_DONE
