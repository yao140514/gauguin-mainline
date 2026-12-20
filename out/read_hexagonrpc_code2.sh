#!/bin/bash
cd /home/yao14/gauguin/dl/hexagonrpc-0.4.0
echo "=== rpcd.c 320-470 ==="
sed -n '320,470p' hexagonrpcd/rpcd.c
echo "=== rpcd_builder.c 90-230 ==="
sed -n '90,230p' hexagonrpcd/rpcd_builder.c
echo "=== 本地 los24/lineage24 目录 ==="
ls /home/yao14/gauguin/lineage24 2>/dev/null | head -15
ls /home/yao14/gauguin/los24 2>/dev/null | head -15
echo "=== WSL 里找 gauguin 的 sensor 配置文件 ==="
find /home/yao14/gauguin -maxdepth 5 \( -iname "*sensor*" -o -iname "sns_reg*" \) -not -path "*/linux-*" -not -path "*/.git/*" 2>/dev/null | head -30
echo READ2_DONE
