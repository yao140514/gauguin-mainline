#!/bin/bash
D=/home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom
echo "=== files ==="
ls -la $D/lagoon.dts $D/gauguin-sm6350-overlay.dts 2>/dev/null
echo "=== reserved-memory line in lagoon.dts ==="
grep -n "reserved-memory" $D/lagoon.dts | head -5
L=$(grep -n "reserved-memory" $D/lagoon.dts | head -1 | cut -d: -f1)
echo "LINE=$L"
if [ -n "$L" ]; then sed -n "${L},$((L+170))p" $D/lagoon.dts; fi
echo "=== gauguin overlay: memory mentions ==="
grep -n "memory\|reserved" $D/gauguin-sm6350-overlay.dts 2>/dev/null | head -20
echo LAGOON_MEM_DUMP_DONE
