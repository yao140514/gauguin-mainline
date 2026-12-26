#!/bin/sh
echo "=== files containing 140514 ==="
grep -rIl "140514" /etc /root /home /usr/local /opt 2>/dev/null | head -25
echo "=== /root big files ==="
find /root -maxdepth 2 -size +5M -exec ls -lh {} \; 2>/dev/null | head -12
echo "=== Download dir ==="
ls -la /home/gauguin/Downloads 2>/dev/null | head -12
echo "=== .config ==="
ls /home/gauguin/.config 2>/dev/null | head -20
echo "=== var/lib big ==="
du -xh --max-depth=1 /var/lib /var/cache /var/log 2>/dev/null | sort -h | tail -10
echo IMGPREP_SCAN2_DONE
