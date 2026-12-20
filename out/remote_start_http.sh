#!/bin/bash
systemctl stop pyhttp 2>/dev/null
systemctl reset-failed pyhttp 2>/dev/null
pkill -f '[p]yhttp_dev.py' 2>/dev/null
sleep 0.3
if [ -x /usr/bin/ionice ]; then
  IONICE="/usr/bin/ionice -c 3"
else
  IONICE=""
fi
systemd-run --unit=pyhttp --collect $IONICE /usr/bin/nice -n 10 /usr/bin/python3 /tmp/pyhttp_dev.py 8899 2>&1 | tail -2
sleep 1.5
echo "active=$(systemctl is-active pyhttp)"
systemctl status pyhttp --no-pager 2>&1 | tail -3
pgrep -af '[p]yhttp_dev.py'
uptime
echo REMOTE_START_DONE
