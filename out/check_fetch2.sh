#!/bin/bash
cd /home/yao14/gauguin/dl
ls -la hexagonrpcd.tar.gz iio-sensor-proxy.tar.gz 2>&1
echo "=== hexagonrpcd tar 内容 ==="
tar -tzf hexagonrpcd.tar.gz 2>&1 | head -50
echo "=== 是否还有 git clone ==="
pgrep -fa "git clone" | head -3 || echo "no clone running"
echo "=== 构建日志（真实路径） ==="
ls -la /home/yao14/gauguin/out/build-fastrpc.log 2>&1
tail -c 600 /home/yao14/gauguin/out/build-fastrpc.log 2>&1 | tr -d '\r'
echo
echo FETCH2_CHECK_DONE
