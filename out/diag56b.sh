#!/bin/bash
SSH="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.56"
$SSH 'bash -s' <<'EOF'
echo "=== mount root ==="; findmnt / ; findmnt /etc 2>/dev/null | head -3
echo "=== ls systemd system ==="; ls -la --time-style=long-iso /etc/systemd/system/ 2>&1 | head -30
echo "=== find wdt ==="; find / -xdev -iname '*wdt*' -o -xdev -iname '*watchdog*' 2>/dev/null | head -30
echo "=== grep wdt-feed ==="; grep -rIl 'wdt-feed' /etc /usr/local /usr/lib/systemd /root /home/gauguin 2>/dev/null | head -20
echo "=== systemctl status ==="; systemctl status wdt-feed --no-pager 2>&1 | head -20
echo "=== procs wdt ==="; ps -eo pid,ppid,etime,cmd | grep -E 'watchdog|sleep 2' | grep -v grep | head -10
echo "=== rsync/sw ==="; which rsync; free -h | head -2; swapon --show 2>&1 | head -3
echo "=== dmesg head 80 ==="; dmesg | head -80
EOF
