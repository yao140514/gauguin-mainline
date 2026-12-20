#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== CLS_H enums (wcd-clsh-v2.h) ==="
grep -n "CLS_H_" $K/sound/soc/codecs/wcd-clsh-v2.h | head -30
echo "=== wcd-clsh-v2.c mode handling ==="
grep -n "CLS_H_LOHIFI\|CLS_H_ULP\|CLS_H_HIFI\|CLS_H_NORMAL\|CLS_H_AB\|CLS_H_LP" $K/sound/soc/codecs/wcd-clsh-v2.c | head -60
echo "=== RX HPH Mode enum in wcd937x.c ==="
grep -n "RX HPH Mode" -B2 -A6 $K/sound/soc/codecs/wcd937x.c | head -50
echo "=== hph mode put/get ==="
grep -n "rx_hph_mode_put\|rx_hph_mode_get\|hph_mode" $K/sound/soc/codecs/wcd937x.c | head -30
echo "=== wcd937x.c clsh mode usage ==="
grep -n "wcd_clsh_ctrl_set_mode\|CLSH_EVENT\|WCD_CLSH_EVENT\|WCD_CLSH_STATE" $K/sound/soc/codecs/wcd937x.c | head -40
echo "=== vendor mixer xml CLS_H refs ==="
if [ -f /home/yao14/gauguin/tmp/mixer_paths_lagoonqrd.xml ]; then
  grep -n "CLS_H\|HPH Mode\|HPH_MODE" /home/yao14/gauguin/tmp/mixer_paths_lagoonqrd.xml | head -40
  echo "--- count ---"; wc -l /home/yao14/gauguin/tmp/mixer_paths_lagoonqrd.xml
else
  echo "vendor xml missing"
fi
echo "=== wcd937x.c RX HPH mode related defines ==="
grep -rn "LOHIFI" $K/sound/soc/codecs/ | head -30
echo REFS_LOHIFI_DONE
