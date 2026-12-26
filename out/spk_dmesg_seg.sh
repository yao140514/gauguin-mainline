#!/bin/sh
echo "=== context around first Invalid Channel mode ==="
dmesg | grep -n -B16 "Invalid Channel mode" | head -42
echo "=== count ==="
dmesg | grep -c "Invalid Channel mode"
echo "=== Q6RT/Q6DMA/Q6PREP/PCM ==="
dmesg | grep -E "Q6RT|Q6DMA|Q6PREP|pcm" | tail -18
echo SPKSEG_DONE
