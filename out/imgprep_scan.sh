#!/bin/sh
echo "=== files containing 140514 ==="
grep -rIl "140514" /etc /root /home /usr/local /opt/thorium 2>/dev/null | head -30
echo "=== wifi profiles ==="
ls -la /etc/NetworkManager/system-connections/ 2>/dev/null
echo "=== ssh keys ==="
ls -la /root/.ssh /home/gauguin/.ssh 2>/dev/null | head -12
echo "=== history ==="
ls -la /root/.bash_history /home/gauguin/.bash_history 2>/dev/null
echo "=== shadow users ==="
awk -F: '{print $1": len="length($2)" prefix="substr($2,1,3)}' /etc/shadow | head -14
echo "=== big dirs ==="
du -xh --max-depth=1 /home/gauguin /root /var /opt 2>/dev/null | sort -h | tail -16
echo IMGPREP_SCAN_DONE
