#!/system/bin/sh
cd /sys/kernel/tracing
echo 0 > tracing_on
echo "LINES=$(wc -l < trace)"
echo "WR=$(grep -c regmap_reg_write trace)"
echo "RD=$(grep -c regmap_reg_read trace)"
echo "DAPM=$(grep -c snd_soc_dapm trace)"
echo "===NAMES==="
grep -oE 'name="[^"]+"' trace | sort | uniq -c | sort -rn | head -15
echo "===WCDWR_FIRST40==="
grep regmap_reg_write trace | grep -i wcd | head -40
echo "===RMACRO_WR==="
grep regmap_reg_write trace | grep -iE 'rx_macro|rxmacro|macro' | head -20
echo "===WCDWR_COUNT==="
grep regmap_reg_write trace | grep -ci wcd
echo "===LAST20==="
tail -20 trace
