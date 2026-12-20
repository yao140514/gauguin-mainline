#!/bin/sh
echo "=== /var/lib detail ==="; du -xh --max-depth=1 /var/lib 2>/dev/null | sort -h | tail -8
echo "=== /var/log detail ==="; du -xh --max-depth=1 /var/log 2>/dev/null | sort -h | tail -6
echo "=== /root imgs ==="; ls -la /root/*.img 2>/dev/null
echo "=== chromium preinst ==="; head -25 /var/lib/dpkg/tmp.ci/preinst 2>/dev/null
echo "=== snapd? ==="; ls -la /var/lib/snapd 2>/dev/null | head -5; ps auxww | grep -E "snap" | grep -v grep | head -5
echo "=== dpkg status ==="; ls -la /var/lib/dpkg/lock* 2>/dev/null
echo DISKCHK2_DONE
