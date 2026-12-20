#!/bin/sh
# 查看上一次启动的最后日志，找重启原因
echo "=== boots ==="
journalctl --list-boots 2>&1 | tail -5
echo "=== prev boot last 30 ==="
journalctl -b -1 --no-pager -n 30 2>&1 | tail -30
echo "=== prev boot kernel crashes ==="
journalctl -k -b -1 --no-pager 2>&1 | grep -iE 'panic|Oops|BUG|watchdog|hardware error|reset' | tail -10
