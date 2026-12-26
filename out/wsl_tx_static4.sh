#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== wcd937x.h port enum ==="
sed -n '485,520p' $K/sound/soc/codecs/wcd937x.h
echo "=== m_port_map usage ==="
grep -rn "m_port_map" $K/sound/soc/codecs/wcd937x-sdw.c $K/sound/soc/codecs/wcd937x.c $K/sound/soc/codecs/wcd-sdw-common.c $K/sound/soc/codecs/wcd93xx-sdw-common.c $K/sound/soc/codecs/*.h 2>/dev/null | head -30
echo "=== wcd937x connect_port ==="
grep -n -B3 -A40 "static int wcd937x_connect_port\|int wcd937x_connect_port\|wcd937x_set_swr_port" $K/sound/soc/codecs/wcd937x.c | head -80
echo "=== txmacro swr adc widgets ==="
grep -n "TX SWR_ADC\|SWR_ADC0\|SWR_ADC1\|SWR_ADC2\|SWR_ADC3" $K/sound/soc/codecs/lpass-tx-macro.c | head -30
echo "=== done ==="
