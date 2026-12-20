#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
cp -a $F $F.bak-hphtext
python3 $WS/out/patch_hphtext.py
echo "=== verify table ==="
grep -n "rx_hph_mode_mux_text" -A 4 $F | head -10
echo "=== verify put case ==="
grep -n "case CLS_AB_LOHIFI" $F
echo "=== start build ==="
bash /home/yao14/gauguin/scripts/build-gauguin.sh > $WS/out/build-hphtext.log 2>&1
echo "BUILD_RC=$?"
echo "=== tail log ==="
tail -25 $WS/out/build-hphtext.log
echo "=== boot.img ==="
ls -la /home/yao14/gauguin/out/boot.img
sha256sum /home/yao14/gauguin/out/boot.img
cp -a /home/yao14/gauguin/out/boot.img $WS/out/boot-apps78-hphtext.img
echo BUILD_HPHTEXT_DONE
