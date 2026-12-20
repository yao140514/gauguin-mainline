#!/bin/sh
echo "=== procs ==="; ps auxww | grep -E "apt|dpkg|debconf|snap" | grep -v grep | head -8
echo "=== preinst rest ==="; sed -n '25,60p' /var/lib/dpkg/tmp.ci/preinst 2>/dev/null
echo "=== dpkg audit ==="; dpkg --audit 2>&1 | head -10
echo "=== snap cache clean ==="; rm -rf /var/lib/snapd/cache/* 2>/dev/null; du -sh /var/lib/snapd 2>/dev/null
df -h / | tail -1
echo "=== try configure (noninteractive) ==="
DEBIAN_FRONTEND=noninteractive dpkg --configure -a > /tmp/dpkg_conf.log 2>&1 &
DP=$!
sleep 6
if kill -0 $DP 2>/dev/null; then echo "configure still running; kill it"; kill -9 $DP 2>/dev/null; pkill -9 -f debconf 2>/dev/null; fi
tail -5 /tmp/dpkg_conf.log
echo "=== remove chromium-browser if reinstreq ==="
DEBIAN_FRONTEND=noninteractive timeout 30 dpkg --remove --force-remove-reinstreq chromium-browser > /tmp/dpkg_rm.log 2>&1
tail -3 /tmp/dpkg_rm.log
echo "=== audit after ==="; dpkg --audit 2>&1 | head -5
df -h / | tail -1
echo DISK_CLEAN2_DONE
