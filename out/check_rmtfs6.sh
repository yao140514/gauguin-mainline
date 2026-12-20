#!/bin/sh
# 检查 rmtfs 是否有失败日志（全量本 boot）
echo "=== rmtfs journal boot0 ==="
journalctl -u rmtfs -b 0 --no-pager 2>&1 | tail -30
echo "=== modemst partitions ==="
ls -la /dev/disk/by-partlabel/modemst1 /dev/disk/by-partlabel/modemst2 /dev/disk/by-partlabel/fsc /dev/disk/by-partlabel/fsg 2>&1
echo "=== rmtfs process fds ==="
pid=$(pgrep -f '^/usr/bin/rmtfs' | head -1)
echo pid=$pid
ls -l /proc/$pid/fd 2>/dev/null | head -15
