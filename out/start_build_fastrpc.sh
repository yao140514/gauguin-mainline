#!/bin/bash
set -e
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
G=/home/yao14/gauguin
# 确认没有残留 make
if pgrep -fa "make ARCH=arm64" | grep -q .; then
  echo "BUILD_ALREADY_RUNNING:"; pgrep -fa "make ARCH=arm64" | head -5; exit 0
fi
cp -n "$G/scripts/build-gauguin.sh" "$G/scripts/build-gauguin.sh.bak-fastrpc-$(date +%Y%m%d-%H%M%S)"
cp "$WS/scripts/build-gauguin.sh" "$G/scripts/build-gauguin.sh"
diff -q "$WS/scripts/build-gauguin.sh" "$G/scripts/build-gauguin.sh" && echo SYNC_OK
grep -n "QCOM_FASTRPC" "$G/scripts/build-gauguin.sh"
nohup bash "$G/scripts/build-gauguin.sh" > "$G/out/build-fastrpc.log" 2>&1 &
echo "BUILD_PID=$!"
sleep 2
tail -5 "$G/out/build-fastrpc.log"
