#!/bin/sh
echo "=== 1) remove old boot imgs in /root (keep newest backup 0508) ==="
rm -f /root/boot-apps78-hphtext.img /root/boot-clshfsm.img /root/boot-clshlog.img \
      /root/boot-cs35l41.img \
      /root/boot-sde55-backup-1219-2020.img /root/boot-sde55-backup-1219-2025.img /root/boot-sde55-backup-1219-2030.img \
      /root/boot-sde55-backup-cs35l41-1016-0503.img /root/boot-sde55-backup-cs35l41-1016-0505.img
ls -la /root/*.img 2>/dev/null
echo "=== 2) journal vacuum to 30M ==="
journalctl --vacuum-size=30M 2>&1 | tail -2
echo "=== 3) apt archives clean (keep chromium-browser deb) ==="
find /var/cache/apt/archives -name '*.deb' ! -name 'chromium-browser*' -delete 2>/dev/null
ls /var/cache/apt/archives/*.deb 2>/dev/null | wc -l
echo "=== 4) kill stuck chromium install ==="
ps auxww | grep -E "apt install|dpkg --status-fd|debconf/frontend|dpkg/tmp.ci" | grep -v grep | head -5
kill -9 2947 3023 3040 3052 2>/dev/null
pkill -9 -f "snap install" 2>/dev/null
pkill -9 -f "chromium-browser" 2>/dev/null
sleep 1
echo "=== 5) snapd size ==="
du -sh /var/lib/snapd 2>/dev/null; du -xh --max-depth=1 /var/lib/snapd 2>/dev/null | sort -h | tail -6
echo "=== 6) df now ==="; df -h / | tail -1
echo DISK_CLEAN_DONE
