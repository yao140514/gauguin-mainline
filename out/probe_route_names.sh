#!/bin/sh
echo "=== 所有含 RX_CODEC / TX_CODEC 的控件 ==="
amixer -c 0 scontrols 2>/dev/null | grep -iE "RX_CODEC|TX_CODEC" | sed 's/^/  /'
echo
echo "=== 逐个尝试读取播放 BE 路由控件 ==="
for n in "RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1" "MultiMedia1 Mixer RX_CODEC_DMA_RX_0" "RX_CODEC_DMA_RX_0 Playback" "WCD Playback"; do
  echo "--- $n"
  amixer -c 0 sget name="$n" 2>&1 | head -4
done
echo
echo "=== amixer 全局音量重建检查 ==="
amixer -c 0 sget 'RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 2>/dev/null | head -5
echo
echo "=== /sys/kernel/debug/asoc 结构 ==="
ls /sys/kernel/debug/asoc/ 2>/dev/null
ls /sys/kernel/debug/asoc/*/ 2>/dev/null | head -30
echo
echo "=== q6routing / q6adm debug ==="
ls -d /sys/kernel/debug/*q6* /sys/kernel/debug/*asm* /sys/kernel/debug/*adm* 2>/dev/null
ls /sys/kernel/debug/qcom 2>/dev/null | head
