#!/bin/sh
# 查看 rmtfs 帮助与全部分区名（只读）
echo "=== rmtfs help ==="
rmtfs --help 2>&1 | head -30
echo "=== all partlabels ==="
ls /dev/disk/by-partlabel/ 2>/dev/null
echo "=== rmtfs status ==="
systemctl status rmtfs --no-pager 2>&1 | head -12
