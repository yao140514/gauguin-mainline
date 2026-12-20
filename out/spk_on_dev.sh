#!/bin/sh
echo "=== current mixer ==="
amixer -c 0 cget name='TERT_MI2S_RX Audio Mixer MultiMedia1' 2>&1 | grep -E "values"
amixer -c 0 cget name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 2>&1 | grep -E "values"
echo "=== set mixer (speaker path on) ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 2>&1 | tail -1
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1 2>&1 | tail -1
echo "=== gain ==="
amixer -c 0 cset name='Digital PCM Volume' 0dB 2>&1 | tail -1
amixer -c 0 cset name='Analog PCM Volume' 0.5dB 2>&1 | tail -1
echo "=== pipewire sinks ==="
su - gauguin -c 'mkdir -p /run/user/1000; XDG_RUNTIME_DIR=/run/user/1000 pactl list short sinks 2>&1' | head -6
echo "=== default sink ==="
su - gauguin -c 'XDG_RUNTIME_DIR=/run/user/1000 pactl get-default-sink 2>&1' | head -2
echo SPKON_DONE
