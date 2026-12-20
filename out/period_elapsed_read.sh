#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/sound/core/pcm_lib.c
echo "=== snd_pcm_period_elapsed ==="
L=$(grep -n "void snd_pcm_period_elapsed" $F | head -1 | cut -d: -f1)
sed -n "$((L-30)),$((L+55))p" $F
echo PERIOD_ELAPSED_READ_DONE
