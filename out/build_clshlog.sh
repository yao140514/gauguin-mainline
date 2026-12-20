#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd-clsh-v2.c
cp -a $F $F.bak-clshlog
python3 $WS/out/patch_clsh_log.py
echo "=== verify ==="
grep -n "CLSH3" $F
echo "=== build ==="
bash /home/yao14/gauguin/scripts/build-gauguin.sh > $WS/out/build-clshlog.log 2>&1
echo "BUILD_RC=$?"
tail -8 $WS/out/build-clshlog.log
ls -la /home/yao14/gauguin/out/boot.img
sha256sum /home/yao14/gauguin/out/boot.img
cp -a /home/yao14/gauguin/out/boot.img $WS/out/boot-apps78-clshlog.img
echo BUILD_CLSHLOG_DONE
