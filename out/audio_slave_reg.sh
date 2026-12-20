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

D=/sys/kernel/debug/soundwire/master-2-0
echo "=== master-2-0 目录 ==="
ls -1 $D
SL=$D/sdw:2:0:0217:010a:00:4
echo "=== slave 目录 ==="
ls -1 $SL 2>/dev/null

aplay -D hw:0,0 /tmp/t6.wav >/dev/null 2>&1 &
AP=$!
sleep 2
echo
echo "=== 播放中 slave 寄存器(DPn) ==="
if [ -f "$SL/registers" ]; then
  for a in 000 002 020 022 100 102 120 122 124 12a 200 202 220; do
    grep -iE "^0*$a:" "$SL/registers" | sed 's/^/  /'
  done
else
  echo "  (no registers file)"
fi
echo
echo "=== 播放中 master 寄存器(端口/帧) ==="
if [ -f "$D/qualcomm-sdw/registers" ]; then
  for a in 1124 1128 112c 1224 1228 0x1124; do
    grep -iE "^0*${a#0x}:" "$D/qualcomm-sdw/registers" | sed 's/^/  /'
  done
fi
wait $AP
echo "--- 播放结束 ---"
