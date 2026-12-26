#!/bin/bash
SSH="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.56"
$SSH 'bash -s' <<'EOF'
echo "=== current + baks ==="
for f in /etc/systemd/system/wdt-feed.service /etc/systemd/system/wdt-feed.service.bak*; do
  echo "--- $f"; stat -c '%s %y %i' "$f"; head -8 "$f"; echo
done
cp -a /etc/systemd/system/wdt-feed.service /etc/systemd/system/wdt-feed.service.bak-$(date +%H%M%S)
cat > /etc/systemd/system/wdt-feed.service <<'EOS'
[Unit]
Description=Hardware watchdog feeder (fd kept open)
[Service]
Type=simple
ExecStart=/bin/sh -c 'exec 3>/dev/watchdog; while true; do echo 1 >&3; sleep 2; done'
Restart=always
[Install]
WantedBy=multi-user.target
EOS
chmod 644 /etc/systemd/system/wdt-feed.service
chattr +i /etc/systemd/system/wdt-feed.service 2>&1 || echo "chattr failed"
systemctl daemon-reload
systemctl restart wdt-feed
sleep 4
echo "=== after ==="
systemctl is-active wdt-feed; ps -eo pid,cmd | grep -E 'watchdog' | grep -v grep | head -5
lsattr /etc/systemd/system/wdt-feed.service 2>&1
ls -la --time-style=long-iso /etc/systemd/system/wdt-feed.service
sync
EOF
