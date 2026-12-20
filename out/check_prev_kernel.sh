#!/bin/sh
# 看上一次启动的内核日志尾部（找崩溃瞬间）
echo "=== last boot ==="
journalctl --list-boots 2>&1 | tail -3
echo "=== prev boot kernel tail ==="
journalctl -k -b -1 --no-pager 2>&1 | tail -40
echo "=== prev boot trace? ==="
journalctl -k -b -1 --no-pager 2>&1 | grep -iE 'adsp|crash|watchdog|hrtimer|BUG|Oops|Call trace' | tail -20
