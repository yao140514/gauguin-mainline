#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== SPA add_master / WCDHWP / active_ports locations ==="
grep -rn "SPA add_master\|WCDHWP\|active_ports" $K/sound/soc/codecs/wcd937x*.c $K/drivers/soundwire/*.c | head -25
echo "=== wcd937x-sdw hw_params region ==="
grep -n "static int wcd937x_sdw_hw_params\|sdw_stream_add_slave\|sdw_stream_add_master" $K/sound/soc/codecs/wcd937x-sdw.c
sed -n '/static int wcd937x_sdw_hw_params/,/^}/p' $K/sound/soc/codecs/wcd937x-sdw.c | head -90
echo "=== qcom sdw.c prepare ==="
sed -n '460,560p' $K/sound/soc/qcom/sdw.c
echo "=== done ==="
