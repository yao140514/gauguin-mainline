#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd-clsh-v2.c
cp -a $F $F.bak-clshfsm
python3 $WS/out/patch_clsh_fsm.py
echo "=== verify fsm ==="
grep -n "combined states\|ctrl->state & nstate\|ctrl->state |= nstate" $F
echo "=== build ==="
bash /home/yao14/gauguin/scripts/build-gauguin.sh > $WS/out/build-clshfsm.log 2>&1
echo "BUILD_RC=$?"
ls -la /home/yao14/gauguin/out/boot.img
sha256sum /home/yao14/gauguin/out/boot.img
cp -a /home/yao14/gauguin/out/boot.img $WS/out/boot-apps80-clshfsm.img
echo BUILD_CLSHFSM_DONE
