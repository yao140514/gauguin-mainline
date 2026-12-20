#!/bin/bash
cd /home/yao14/gauguin/libssc
echo "=== libssc 中 proximity 相关源码 ==="
ls src | grep -i prox
grep -rn "proximity" src/*.c src/*.h | head -30
echo "=== UNKNOWN 错误定义 ==="
grep -rn "UNKNOWN\|SSC_ERROR_" src/*.h src/*.c | head -30
echo "=== ssccli proximity 处理 ==="
grep -rn "proximity" utils/*.c 2>/dev/null | head -20
ls utils 2>/dev/null
echo "=== proto 里 proximity ==="
grep -n -i "proximity" data/*.proto | head -20
echo SRC_PROX_DONE
