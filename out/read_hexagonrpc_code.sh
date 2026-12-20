#!/bin/bash
cd /home/yao14/gauguin/dl/hexagonrpc-0.4.0
echo "=== hexagonrpcd.1 ==="
cat hexagonrpcd/hexagonrpcd.1
echo "=== meson.build ==="
cat meson.build
echo "=== rpcd.c (main/opts) ==="
sed -n '1,140p' hexagonrpcd/rpcd.c
echo "=== grep 路径/关键字 ==="
grep -rnE "firmware|/vendor|/system|persist|sensors|share/qcom|/lib|/usr" hexagonrpcd/*.c hexagonrpcd/*.h | head -60
echo READ_CODE_DONE
