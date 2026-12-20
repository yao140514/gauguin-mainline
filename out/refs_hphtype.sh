#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
V=/home/yao14/gauguin/los24/techpack/audio/asoc/codecs/wcd937x/wcd937x.c
X=/home/yao14/gauguin/tmp/mixer_paths_lagoonqrd.xml
echo "=== mainline HPH Type / Impedance controls ==="
grep -n "HPH Type\|hph_type\|HPH Impedance\|HPHL Impedance\|hph_impedance\|HPHL_IMPEDANCE" $K/sound/soc/codecs/wcd937x.c | head -20
echo "=== mainline code around HPH Type ==="
grep -n "\"HPH Type\"" -B4 -A8 $K/sound/soc/codecs/wcd937x.c | head -40
echo "=== vendor HPH Type / Impedance ==="
grep -n "HPH Type\|hph_type\|HPH Impedance\|HPHL Impedance" $V | head -20
echo "=== vendor xml HPH Type/Impedance ==="
grep -n "HPH Type\|HPHL Impedance\|HPHR Impedance" $X | head -20
echo "=== mainline enum text for HPH type ==="
grep -n "hph_type_text\|hph_impedance" $K/sound/soc/codecs/wcd937x.c | head -20
echo REFS_HPHTYPE_DONE
