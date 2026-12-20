#!/bin/bash
cd /home/yao14/gauguin/dl/hexagonrpc-0.4.0
echo "=== grep sns_registry ==="
grep -rn "sns_registry" . | head
echo "=== localctl.c ==="
sed -n '1,130p' hexagonrpcd/localctl.c
echo "=== interfaces.c ==="
sed -n '1,90p' hexagonrpcd/interfaces.c
echo "=== upstream tags ==="
curl -sS --connect-timeout 8 --max-time 20 https://api.github.com/repos/linux-msm/hexagonrpc/tags 2>&1 | grep '"name"' | head -12
echo "=== upstream main meson version ==="
curl -sS --connect-timeout 8 --max-time 20 https://raw.githubusercontent.com/linux-msm/hexagonrpc/main/meson.build 2>&1 | head -8
echo "=== main 里搜 sns_registry (git ls remote?) ==="
git ls-remote --heads --tags https://github.com/linux-msm/hexagonrpc.git 2>&1 | tail -15
echo LOCALCTL_DONE
