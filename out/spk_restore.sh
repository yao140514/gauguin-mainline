#!/bin/sh
echo "=== before ==="
amixer -c 0 cget name='TERT_MI2S_RX Audio Mixer MultiMedia1' 2>&1 | tail -1
amixer -c 0 cget name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 2>&1 | tail -1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1 >/dev/null 2>&1
echo "=== after ==="
amixer -c 0 cget name='TERT_MI2S_RX Audio Mixer MultiMedia1' 2>&1 | tail -1
amixer -c 0 cget name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 2>&1 | tail -1
amixer -c 0 cget name='Digital PCM Volume' 2>&1 | sed -n '3p'
echo "=== pcm0p ==="; cat /proc/asound/card0/pcm0p/sub0/status 2>/dev/null | head -3
echo "=== df ==="; df -h / | tail -1
echo "=== du top ==="; du -xh --max-depth=1 / 2>/dev/null | sort -h | tail -8
echo SPKRESTORE_DONE
