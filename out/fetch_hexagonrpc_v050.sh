#!/bin/bash
cd /home/yao14/gauguin/dl
curl -fsSL --connect-timeout 10 --max-time 120 -o hexagonrpc-0.5.0.tar.gz \
  https://codeload.github.com/linux-msm/hexagonrpc/tar.gz/refs/tags/v0.5.0 && echo DL_OK || echo DL_FAIL
ls -la hexagonrpc-0.5.0.tar.gz
rm -rf hexagonrpc-0.5.0
tar xzf hexagonrpc-0.5.0.tar.gz
echo "=== 0.5.0 文件 ==="
find hexagonrpc-0.5.0 -maxdepth 3 -type f | grep -E "hexagonrpcd/|include/" | sort | head -60
echo "=== grep sns_registry ==="
grep -rn "sns_registry\|sns_reg_version" hexagonrpc-0.5.0 | head -20
echo "=== README 新内容/CHANGELOG? ==="
ls hexagonrpc-0.5.0
echo V050_INSPECT_DONE
