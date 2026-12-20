#!/bin/sh
C="amixer -c 0 cset name"
$C='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
$C='RX_MACRO RX1 MUX' 'AIF1_PB' >/dev/null
$C='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
$C='RX INT1_1 MIX1 INP0' 'RX1' >/dev/null
$C='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
$C='RX INT1 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
$C='RX_EAR Mode Switch' 1 >/dev/null
$C='RDAC3_MUX' 'RX1' >/dev/null
$C='EAR_RDAC Switch' 1 >/dev/null
$C='CLSH PA Switch' 1 >/dev/null
$C='EAR_PA Volume' 0 >/dev/null
$C='RX_RX0 Digital Volume' 84 >/dev/null
$C='RX_RX1 Digital Volume' 84 >/dev/null
$C='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null
echo "--- mixer 已设，开始后台播放 ---"
aplay -D hw:0,0 /tmp/t6.wav >/tmp/aplay_ro.log 2>&1 &
AP=$!
sleep 2
R=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
echo "=== 播放中 codec 寄存器 ==="
for a in 3001 3008 3009 300a 300b 30a4 340d 340e 340f 344e 344f 3450 3451 3465 34c0; do
  grep -iE "^0*$a:" $R | sed 's/^/  /'
done
echo
echo "=== 播放中 SWR master-2(slr) 关键寄存器 ==="
ls /sys/kernel/debug/soundwire/master-2-0/ 2>/dev/null
wait $AP
echo "--- aplay 结束 ---"
cat /tmp/aplay_ro.log
