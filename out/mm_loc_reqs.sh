#!/bin/sh
# 列出 MM debug 日志中所有 LOC 请求/响应/指示的消息名
journalctl -u ModemManager --no-pager --since "-40 minutes" 2>/dev/null | awk '
/<<<<<<   service = "loc"/ { inloc=1 }
/<<<<<<   message     = / { if (inloc) { print $0; inloc=0 } }
' | sort | uniq -c | sort -rn | head -20
echo "=== alternation: show sequence of loc message flags ==="
journalctl -u ModemManager --no-pager --since "-40 minutes" 2>/dev/null | awk '
/<<<<<<   service = "loc"/ { svc=1 }
/<<<<<<   flags       = / { fl=$0 }
/<<<<<<   message     = / { if (svc) { print fl " | " $0; svc=0 } }
' | tail -40
echo "=== DONE ==="
