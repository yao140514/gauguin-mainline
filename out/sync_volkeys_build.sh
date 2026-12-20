#!/bin/bash
# 同步音量键补丁与构建脚本到 WSL 副本
set -e
W=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
cp $W/scripts/build-gauguin.sh /home/yao14/gauguin/scripts/build-gauguin.sh
cp $W/patches/patch_volume_keys.py /home/yao14/gauguin/patches/patch_volume_keys.py
chmod +x /home/yao14/gauguin/scripts/build-gauguin.sh
grep -n "patch_volume_keys" /home/yao14/gauguin/scripts/build-gauguin.sh
ls -la /home/yao14/gauguin/patches/patch_volume_keys.py
echo SYNC_DONE
