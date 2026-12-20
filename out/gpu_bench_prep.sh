#!/bin/bash
# 准备 GPU benchmark：检查 apt 与 glmark2 包
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== apt update ==="
apt-get update -qq 2>&1 | tail -3
echo "=== glmark2 包 ==="
apt-cache policy glmark2-es2 glmark2-es2-wayland glmark2 2>&1 | head -20
echo GPU_BENCH_PREP_DONE
' 2>&1
echo "SCRIPT_RC=$?"
