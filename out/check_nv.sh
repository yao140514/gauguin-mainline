#!/bin/sh
# 检查 modemst 分区内容、modem 状态、MM 最新日志
echo "=== modemst sizes ==="
blockdev --getsize64 /dev/sdf2 /dev/sdf3 2>/dev/null
echo "=== head bytes of modemst1 ==="
dd if=/dev/sdf2 bs=256 count=1 status=none 2>/dev/null | od -An -tx1 | head -4
echo "=== head bytes of modemst2 ==="
dd if=/dev/sdf3 bs=256 count=1 status=none 2>/dev/null | od -An -tx1 | head -4
echo "=== non-zero count (first 1MB) ==="
dd if=/dev/sdf2 bs=1024 count=1024 status=none 2>/dev/null | tr -d '\0' | wc -c
dd if=/dev/sdf3 bs=1024 count=1024 status=none 2>/dev/null | tr -d '\0' | wc -c
echo "=== remoteproc state ==="
cat /sys/class/remoteproc/remoteproc1/state
echo "=== MM journal tail ==="
journalctl -u ModemManager -b 0 --no-pager 2>&1 | tail -6
echo "=== current op mode ==="
timeout 8 qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -4
