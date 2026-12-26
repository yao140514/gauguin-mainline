#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== wcd937x-sdw.c 60-145 ==="
sed -n '60,145p' $K/sound/soc/codecs/wcd937x-sdw.c
echo "=== qcom sdw.c 440-520 ==="
sed -n '440,520p' $K/sound/soc/qcom/sdw.c
echo "=== qcom.c 1320-1400 ==="
sed -n '1320,1400p' $K/drivers/soundwire/qcom.c
echo "=== done ==="
