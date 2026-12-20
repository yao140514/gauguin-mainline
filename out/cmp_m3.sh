#!/bin/sh
M=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo "=== DIGITAL_CDC_RX0/RX1/RX2_CTL 用法 ==="
grep -n "WCD937X_DIGITAL_CDC_RX0_CTL\|WCD937X_DIGITAL_CDC_RX1_CTL\|WCD937X_DIGITAL_CDC_RX2_CTL" -A3 $M | head -50
echo
echo "=== 寄存器定义值 ==="
grep -n "define WCD937X_DIGITAL_CDC_RX0_CTL\|define WCD937X_ANA_RX_SUPPLIES\|define WCD937X_DIGITAL_CDC_DIG_CLK_CTL\|define WCD937X_DIGITAL_CDC_ANA_CLK_CTL\|define WCD937X_ANA_EAR \|define WCD937X_ANA_HPH " $M
echo
echo "=== swr 端口连接函数 (mainline) ==="
grep -n "connect_port\|disconnect_port\|num_ch\|ch_mask" /home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x-sdw.c | head -30
