#!/bin/sh
echo "=== ps arecord / aplay ==="
ps -ef | grep -E 'arecord|aplay|rec' | grep -v grep
echo "=== custom units ==="
ls -la /etc/systemd/system/ | grep -vE '^total|multi-user|default.target|getty' | head -30
echo "=== systemd timers ==="
systemctl list-timers --no-pager 2>/dev/null | head -20
echo "=== crontab ==="
crontab -l 2>&1 | head
echo "=== rc.local / profile ==="
ls -l /etc/rc.local 2>&1
cat /etc/rc.local 2>/dev/null | head -20
echo "=== sleep test ==="
sh -c 'time sleep 0.05' 2>&1 | head -5
busybox sleep --help 2>&1 | head -5
echo DONE
