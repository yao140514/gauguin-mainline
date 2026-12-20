#!/bin/sh
# 查 MM 启动时服务/CID 分配日志
journalctl -u ModemManager --no-pager --since "-60 minutes" 2>/dev/null | grep -E "03:46:2[0-9]" | grep -iE "allocat|CID|client|service" | head -60
echo "=== after alloc: which services got cid ==="
journalctl -u ModemManager --no-pager --since "-60 minutes" 2>/dev/null | grep -E "03:46:2[0-9]|03:46:3[0-9]" | grep -E "running in proxy|CID|client for service|created QMI|QMI client" | head -60
echo "=== DONE ==="
