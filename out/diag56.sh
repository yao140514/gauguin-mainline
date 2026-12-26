#!/bin/bash
SSH="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.56"
$SSH 'bash -s' <<'EOF'
echo "=== uptime ==="; uptime
echo "=== wdt-feed ==="; ls -la /etc/systemd/system/wdt-feed.service /usr/local/bin/wdt-feed.sh 2>&1; systemctl cat wdt-feed 2>&1 | head -20
echo "=== dmesg tail 60 ==="; dmesg 2>/dev/null | tail -60
echo "=== pstore ==="; ls -la /sys/fs/pstore 2>&1
echo "=== du top ==="; du -x -d1 / 2>/dev/null | sort -n | tail -15
echo "=== big files ==="; find / -xdev -type f -size +40M -printf '%s %p\n' 2>/dev/null | sort -n | tail -25
echo "=== tar.err ==="; ls -la /tmp/tar.err 2>&1; tail -5 /tmp/tar.err 2>&1
echo "=== history last ==="; last -n 5 2>&1 | head -8
EOF
