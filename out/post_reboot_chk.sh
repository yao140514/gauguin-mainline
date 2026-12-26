#!/bin/bash
SSH="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.56"
$SSH 'bash -s' <<'EOF'
echo "=== uptime ==="; uptime
echo "=== wdt-feed ==="; ls -la --time-style=long-iso /etc/systemd/system/wdt-feed.service; lsattr /etc/systemd/system/wdt-feed.service 2>&1; systemctl is-active wdt-feed; ps -eo pid,cmd | grep -E 'watchdog' | grep -v grep | head -4
echo "=== dmesg tail 15 ==="; dmesg | tail -15
echo "=== firefox pkg info ==="
ls -la /usr/lib/firefox/libxul.so
dpkg -S /usr/lib/firefox/libxul.so 2>&1
dpkg -l | grep -i firefox | head -5
cat /usr/lib/firefox/application.ini 2>/dev/null | head -12
ls -la /var/cache/apt/archives/ 2>/dev/null | grep -i -E 'firefox|\.deb' | head -10
echo "=== apt policy firefox ==="
apt-cache policy firefox 2>&1 | head -10
echo "=== mem/load ==="; free -m | head -2; df -h / | tail -1
EOF
