#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
W=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
cd /home/yao14/gauguin
echo "=== pre ==="
du -sh $K
ls -la $K/.config 2>/dev/null
cp $K/.config /tmp/gauguin-7.3.7.config 2>/dev/null && echo config_saved
echo "=== mrproper ==="
make -C $K ARCH=arm64 mrproper > /tmp/mrproper.log 2>&1
echo "mrproper_rc=$?"; tail -2 /tmp/mrproper.log
cp /tmp/gauguin-7.3.7.config $K/.config
du -sh $K
echo "=== tar ==="
tar -czf $W/linux-7.3.7-gauguin-src.tar.gz linux-7.3.7
echo "tar_rc=$?"
ls -la $W/linux-7.3.7-gauguin-src.tar.gz
sha256sum $W/linux-7.3.7-gauguin-src.tar.gz
echo PACK_SRC_DONE
