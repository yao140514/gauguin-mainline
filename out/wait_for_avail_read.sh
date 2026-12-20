#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/sound/core/pcm_lib.c
echo "=== wait_for_avail 定义 ==="
L=$(grep -n "static int wait_for_avail" $F | head -1 | cut -d: -f1)
sed -n "$((L)),$((L+75))p" $F
echo WAIT_FOR_AVAIL_READ_DONE
