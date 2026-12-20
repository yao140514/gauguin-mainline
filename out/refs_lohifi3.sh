#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== vendor xml headphones path (search) ==="
grep -n '<path name="headphones"' /home/yao14/gauguin/tmp/mixer_paths_lagoonqrd.xml
echo "=== vendor xml 3590-3645 ==="
sed -n '3590,3645p' /home/yao14/gauguin/tmp/mixer_paths_lagoonqrd.xml
echo "=== rxmacro RX_HPH PWR Mode ==="
grep -n "RX_HPH PWR\|HPH_PWR\|HPH PWR" $K/sound/soc/codecs/lpass-rx-macro.c | head -30
echo "=== rxmacro enum around 725-745 ==="
sed -n '720,745p' $K/sound/soc/codecs/lpass-rx-macro.c
echo "=== wcd-clsh-v2.c 380-460 ==="
sed -n '380,460p' $K/sound/soc/codecs/wcd-clsh-v2.c
echo "=== wcd-clsh-v2.c 240-350 ==="
sed -n '240,350p' $K/sound/soc/codecs/wcd-clsh-v2.c
echo "=== rxmacro hph pwr set fn ==="
grep -n "hph_pwr\|hphpwr\|HPH_PWR" $K/sound/soc/codecs/lpass-rx-macro.c | head -20
echo REFS_LOHIFI3_DONE
