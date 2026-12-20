#!/bin/bash
C=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs
echo "=== wcd938x RXCLK / AIF route 相关 ==="
grep -n "RXCLK\|RX_MCLK\|WCD AIF1" $C/wcd938x.c | head -30
echo "=== wcd938x 中把 AIF 接到 RX 的 route 或事件 ==="
grep -n -B2 -A6 '"RXCLK"' $C/wcd938x.c | head -50
echo "=== wcd937x 是否有 RXCLK 概念 ==="
grep -n "RXCLK\|RX_MCLK\|rxclk" $C/wcd937x.c $C/wcd937x.h | head
echo WCD938X_RXCLK_READ_DONE
