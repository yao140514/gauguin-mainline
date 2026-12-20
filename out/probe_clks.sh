#!/bin/sh
C="amixer -c 0 cset name"
$C='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
$C='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
$C='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
$C='RX_EAR Mode Switch' 1 >/dev/null
$C='RDAC3_MUX' 'RX1' >/dev/null
$C='EAR_RDAC Switch' 1 >/dev/null
$C='CLSH PA Switch' 1 >/dev/null
$C='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null

echo "=== 播放前 clk 相关 ==="
grep -iE "rx_macro|lpass_rx|lpass_tx|swr|mclk|fsgen" /sys/kernel/debug/clk/clk_summary 2>/dev/null | head -30
aplay -D hw:0,0 /tmp/t8.wav >/dev/null 2>&1 &
AP=$!
sleep 2
echo
echo "=== 播放中 clk 相关 ==="
grep -iE "rx_macro|lpass_rx|lpass_tx|swr|mclk|fsgen" /sys/kernel/debug/clk/clk_summary 2>/dev/null | head -30
echo
echo "=== 播放中 lpass 相关调节器 ==="
cat /sys/kernel/debug/regulator/regulator_summary 2>/dev/null | grep -iE "l11a|l14a|bob" | head
wait $AP
