#!/bin/bash
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
echo "=== build.prop camera/model props ==="
debugfs -R 'cat /build.prop' "$IMG" 2>/dev/null | grep -iE 'model|device|product|brand|camera|hardware' | head -40
echo "=== /lib64/camera ==="
debugfs -R 'ls -l /lib64/camera' "$IMG" 2>/dev/null | head -60
echo "=== /etc/camera/model ==="
debugfs -R 'ls -l /etc/camera/model' "$IMG" 2>/dev/null | head -40
echo "=== /etc/media_lagoon ==="
debugfs -R 'ls -l /etc/media_lagoon' "$IMG" 2>/dev/null | head -40
echo "=== vidhance_hm2 ==="
debugfs -R 'cat /etc/camera/vidhance_calibration_hm2' "$IMG" 2>/dev/null | strings | head -30
echo "=== vidhance_ov16a1q ==="
debugfs -R 'cat /etc/camera/vidhance_calibration_ov16a1q' "$IMG" 2>/dev/null | strings | head -30
echo "=== vidhance_ov8856 ==="
debugfs -R 'cat /etc/camera/vidhance_calibration_ov8856' "$IMG" 2>/dev/null | strings | head -30
echo "=== offsets of sensor names ==="
grep -aob -iE 's5khm2|ov02b1b|ov16a1q|ov8856|imx682|hi259|hi1337' "$IMG" | head -40
