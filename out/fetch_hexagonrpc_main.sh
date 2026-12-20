#!/bin/bash
cd /home/yao14/gauguin/dl
curl -fsSL --connect-timeout 10 --max-time 120 -o hexagonrpc-main.tar.gz \
  https://codeload.github.com/linux-msm/hexagonrpc/tar.gz/refs/heads/main && echo DL_MAIN_OK || echo DL_MAIN_FAIL
ls -la hexagonrpc-main.tar.gz
rm -rf hexagonrpc-main
tar xzf hexagonrpc-main.tar.gz
D=$(ls -d hexagonrpc-main-* 2>/dev/null | head -1)
echo "dir=$D"
grep -rn "sns_registry" "$D" | head -20
echo "=== 0.5.0 与 main 区别 ==="
diff -rq hexagonrpc-0.5.0 "$D" 2>/dev/null | head -20
echo "=== rpcd_builder.c 中 sns_reg 路径 ==="
grep -n "sns_reg\|SENSORS_REGISTRY\|sns_registry" "$D"/hexagonrpcd/rpcd_builder.c | head
echo MAIN_INSPECT_DONE
