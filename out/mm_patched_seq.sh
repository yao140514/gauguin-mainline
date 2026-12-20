#!/bin/sh
# 补丁版 MM 运行以来 LOC 服务消息序列 + Start 失败后日志尾部
echo "=== loc sequence (all) ==="
journalctl -u ModemManager --no-pager --since "-20 minutes" 2>/dev/null | awk '
/<<<<<<   service = "loc"/ { svc=1 }
/<<<<<<   flags       = / { fl=$0 }
/<<<<<<   message     = / { if (svc) { print fl " | " $0; svc=0 } }
' | tail -20
echo "=== tail after failed start ==="
journalctl -u ModemManager --no-pager --since "-20 minutes" 2>/dev/null | grep -n "Couldn't start GPS engine\|GeneralError\|Position Report" | tail -5
journalctl -u ModemManager --no-pager --since "-20 minutes" 2>/dev/null | awk '/GeneralError/,0' | head -50
echo "=== DONE ==="
