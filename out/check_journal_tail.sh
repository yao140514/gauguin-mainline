#!/bin/sh
# 上一次启动的 journal 全量尾部
echo "=== boot -1 journal tail ==="
journalctl -b -1 --no-pager 2>&1 | tail -35
echo "=== boot -2 journal tail ==="
journalctl -b -2 --no-pager 2>&1 | tail -15
