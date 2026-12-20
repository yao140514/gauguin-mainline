#!/bin/sh
B=/sys/kernel/debug/asoc/"Xiaomi Redmi Note 9 Pro 5G"
C="amixer -c 0 cset name"
$C='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
$C='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
$C='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
$C='RX_EAR Mode Switch' 1 >/dev/null
$C='RDAC3_MUX' 'RX1' >/dev/null
$C='EAR_RDAC Switch' 1 >/dev/null
$C='CLSH PA Switch' 1 >/dev/null
$C='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null
dmesg -c >/dev/null 2>&1
aplay -D hw:0,0 /tmp/t8.wav >/tmp/ap.log 2>&1 &
AP=$!
sleep 2
echo "=== MultiMedia1/state ==="
cat "$B/MultiMedia1/state"
echo
echo "=== 各组件 dapm widget 状态 ==="
for comp in 3000000.remoteproc:glink-edge:apr:service@8:routing 3000000.remoteproc:glink-edge:apr:service@4:dais audio-codec-0 3210000.soundwire 3200000.rxmacro; do
  echo "----- $comp -----"
  D="$B/$comp/dapm"
  for f in "$D"/*; do
    [ -f "$f" ] || continue
    printf "  %-55s = " "$(basename "$f")"
    head -c 200 "$f" | tr '\n' ' '
    echo
  done
done
wait $AP
echo
echo "=== 播放期间 dmesg ==="
dmesg | grep -viE "novatek|ath10k|panel|dsi|dpu|wlan" | tail -30
