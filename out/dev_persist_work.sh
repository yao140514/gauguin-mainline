#!/bin/sh
# 把 GPS/MM 工作产物从 /tmp 持久化到 /root/gps-work（rootfs）
set -e
mkdir -p /root/gps-work/patches
cp /tmp/mm-patched-1.23.4.tar.gz /root/gps-work/ 2>/dev/null || true
cp -a /tmp/mm-src /root/gps-work/mm-src 2>/dev/null || true
cp /tmp/mm-build/src/ModemManager /root/gps-work/ModemManager-patched 2>/dev/null || true
cp /tmp/qmi-loc-gan.py /tmp/gpsfix /tmp/qmi-loc-gan.service /root/gps-work/ 2>/dev/null || true
cp /tmp/patch_mm.py /tmp/pmnl.py /root/gps-work/patches/ 2>/dev/null || true
cp /opt/mm-patched/sbin/ModemManager /root/gps-work/ModemManager-installed 2>/dev/null || true
echo "=== /root/gps-work ==="
ls -l /root/gps-work/ | head -20
du -sh /root/gps-work 2>/dev/null
df -h / | tail -1
echo "=== DONE ==="
