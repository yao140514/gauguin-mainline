#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== vendor xml around 450-470 ==="
sed -n '440,475p' /home/yao14/gauguin/tmp/mixer_paths_lagoonqrd.xml
echo "=== vendor xml around 3640-3740 ==="
sed -n '3640,3740p' /home/yao14/gauguin/tmp/mixer_paths_lagoonqrd.xml
echo "=== wcd937x.c 340-380 ==="
sed -n '340,380p' $K/sound/soc/codecs/wcd937x.c
echo "=== wcd937x.c 420-450 ==="
sed -n '420,450p' $K/sound/soc/codecs/wcd937x.c
echo "=== wcd937x.c 489-530 ==="
sed -n '489,530p' $K/sound/soc/codecs/wcd937x.c
echo "=== wcd937x.c 1250-1300 (hph mode put) ==="
sed -n '1250,1300p' $K/sound/soc/codecs/wcd937x.c
echo "=== wcd937x.c 1390-1405 enum ==="
sed -n '1390,1405p' $K/sound/soc/codecs/wcd937x.c
echo "=== 3465/346f defs in wcd937x-sdw.h or headers ==="
grep -rn "3465\|3466\|346c\|346f\|0x346F\|INTR_STATUS_1\|PDM_WD" $K/sound/soc/codecs/wcd937x*.h $K/sound/soc/codecs/wcd937x-sdw.c 2>/dev/null | head -40
echo REFS_LOHIFI2_DONE
