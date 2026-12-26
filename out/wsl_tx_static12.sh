#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== sdw.c lines & tail ==="
wc -l $K/sound/soc/qcom/sdw.c
sed -n '455,560p' $K/sound/soc/qcom/sdw.c
echo "=== sdw stream calls in wcd937x ==="
grep -n "sdw_prepare_stream\|sdw_enable_stream\|sdw_disable_stream\|sdw_deprepare_stream\|sdw_release_stream\|set_stream\|sdw_stream" $K/sound/soc/codecs/wcd937x.c $K/sound/soc/codecs/wcd937x-sdw.c | head -30
echo "=== wcd937x tx trigger / prepare ==="
grep -n "wcd937x_sdw_trigger\|wcd937x_sdw_prepare\|static int wcd937x.*trigger\|tx_shutdown\|tx_trigger" $K/sound/soc/codecs/wcd937x.c $K/sound/soc/codecs/wcd937x-sdw.c | head -15
echo "=== done ==="
