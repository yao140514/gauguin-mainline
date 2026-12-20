#!/bin/sh
D=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4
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
sleep 1

echo "=== 播放中写 DP1_PortCtrl(0x102) = 0x01 ==="
mkdir -p /lib/firmware
printf '\001' > /lib/firmware/dp1pctl.bin
echo dp1pctl.bin > $D/command
echo 0 > $D/command_type
echo 0x102 > $D/start_address
echo 1 > $D/num_bytes
echo 1 > $D/go
sleep 1
echo "--- 回读 0x102 附近 ---"
grep -E "^ *(10[0-3]|12[0-3])	" $D/registers
echo
echo "=== 再试写 DP1_BlockCtrl1(0x101)=0x0f (bps-1 for 16bit) ==="
printf '\017' > /lib/firmware/dp1blk.bin
echo dp1blk.bin > $D/command
echo 0x101 > $D/start_address
echo 1 > $D/num_bytes
echo 1 > $D/go
sleep 1
grep -E "^ *(10[0-3])	" $D/registers
echo
echo "=== dmesg 尾部 ==="
dmesg | tail -5
wait $AP
echo "--- 播放结束 ---"
