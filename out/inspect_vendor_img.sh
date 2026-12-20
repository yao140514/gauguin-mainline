#!/bin/bash
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
echo "=== root ==="
debugfs -R 'ls -l /' "$IMG" 2>/dev/null | head -60
echo "=== etc camera-ish ==="
debugfs -R 'ls -l /etc' "$IMG" 2>/dev/null | grep -iE 'cam|chi|media|qc|sensor' 
echo "=== /etc/camera ==="
debugfs -R 'ls -l /etc/camera' "$IMG" 2>/dev/null | head -100
echo "=== /firmware camera-ish ==="
debugfs -R 'ls -l /firmware' "$IMG" 2>/dev/null | grep -iE 'cam|sensor|hm2|ov|imx' | head -40
