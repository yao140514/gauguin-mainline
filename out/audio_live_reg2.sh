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

aplay -D hw:0,0 /tmp/t6.wav >/dev/null 2>&1 &
AP=$!
sleep 2
cp /sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers /tmp/slave_live.txt
cp /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers /tmp/master_live.txt
wait $AP
echo "=== SLAVE 播放中：DP0/DP1/DP2 段 ==="
awk '/^DP0/,/^DP2$/' /tmp/slave_live.txt | head -40
echo "=== SLAVE 播放中：Bank0 里 0x1xx 段(含前缀空格) ==="
grep -E "^ *1[0-9a-f][0-9a-f]	" /tmp/slave_live.txt | head -30
echo
echo "=== MASTER 播放中：0x11xx / 0x12xx ==="
grep -E "^( *)(112|122|113|123)[0-9a-f]" /tmp/master_live.txt | head -30
echo
echo "=== MASTER 文件前 10 行(格式确认) ==="
head -10 /tmp/master_live.txt
