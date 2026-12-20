#!/bin/sh
C="amixer -c 0 cset name"
$C='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
$C='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
$C='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
$C='RX_EAR Mode Switch' 1 >/dev/null
$C='RDAC3_MUX' 'RX1' >/dev/null
$C='EAR_RDAC Switch' 1 >/dev/null
$C='CLSH PA Switch' 1 >/dev/null
$C='RX_RX0 Digital Volume' 84 >/dev/null
$C='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null

aplay -D hw:0,0 /tmp/t8.wav >/dev/null 2>&1 &
AP=$!
sleep 2
echo "=== regmap 列表 ==="
ls /sys/kernel/debug/regmap/
echo
echo "=== rxmacro regs ==="
cp /sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers /tmp/rxm.txt 2>/dev/null && wc -l /tmp/rxm.txt
echo "=== codec regs ==="
cp /sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers /tmp/cdc.txt 2>/dev/null && wc -l /tmp/cdc.txt
wait $AP
echo "=== rxmacro 全部 ==="
cat /tmp/rxm.txt
echo "=== codec 全部 ==="
cat /tmp/cdc.txt
