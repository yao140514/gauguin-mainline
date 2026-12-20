#!/bin/sh
# 抓 MM 失败 Start 的完整原始报文与响应
journalctl -u ModemManager --no-pager --since "-60 minutes" 2>/dev/null | awk '/03:47:11.*sent message/,/03:47:12/' | head -120
echo "=== DONE ==="
