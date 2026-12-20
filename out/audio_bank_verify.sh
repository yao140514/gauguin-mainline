#!/bin/sh
echo "=== 内核 ==="
uname -r

C="amixer -c 0 cset name"
echo "=== 设置听筒路由 ==="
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
echo "done"

echo "=== 播放 8 秒（听筒）==="
aplay -D hw:0,0 /tmp/t6.wav >/tmp/ap.log 2>&1 &
AP=$!
sleep 2
S=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
echo "--- slave DP1 bank0/bank1 CHANNELEN ---"
grep -E "^ *(12[0-9]|13[0-9])	" "$S"
wait $AP
echo "--- aplay ---"
cat /tmp/ap.log
echo "=== dmesg 尾部 ==="
dmesg | tail -6
