#!/bin/bash
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
echo "=== /etc/sensors ==="
debugfs -R "ls -l /etc/sensors" "$IMG" 2>/dev/null | head -20
echo "=== /etc/sensors/config ==="
debugfs -R "ls -l /etc/sensors/config" "$IMG" 2>/dev/null | head -40
echo "=== /etc/sensors/sns_reg_config ==="
debugfs -R "stat /etc/sensors/sns_reg_config" "$IMG" 2>/dev/null | head -8
echo "=== /dsp ==="
debugfs -R "ls -l /dsp" "$IMG" 2>/dev/null | head -10
echo "=== /dsp/adsp ==="
debugfs -R "ls -l /dsp/adsp" "$IMG" 2>/dev/null | head -40
echo "=== /etc/acdbdata ==="
debugfs -R "ls -l /etc/acdbdata" "$IMG" 2>/dev/null | head -10
echo "=== / ==="
debugfs -R "ls -l /" "$IMG" 2>/dev/null | head -30
echo LIST_VENDOR_DONE
