#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
F=sound/soc/codecs/lpass-va-macro.c
echo "=== va-macro 行数 ==="; wc -l $F
echo "=== of_match / compatible ==="
grep -n "of_device_id\|compatible" $F | head -10
echo "=== probe 函数 ==="
sed -n "$(grep -n 'static int lpass_va_macro_probe' $F | head -1 | cut -d: -f1),+110p" $F
echo "=== clocks 名称使用 ==="
grep -nE 'clk_get|devm_clk|clk_prepare|clk_enable|"mclk"|"npl"' "$F" | head -20
echo "=== runtime pm ops ==="
grep -n "runtime_suspend\|runtime_resume\|SET_RUNTIME_PM_OPS\|pm_runtime" $F | head -20
echo AUDIO_DRV_READ2_DONE
