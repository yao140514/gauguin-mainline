#!/bin/sh
# 补丁版 MM 会话 04:04:20-04:05:10 内 LOC 消息的时间顺序
journalctl -u ModemManager --no-pager --since "2026-10-16 04:04:20" --until "2026-10-16 04:05:10" 2>/dev/null | awk '
/ModemManager\[/ { ts=$1" "$2" "$3; t=$5; next }
/<<<<<<   service = "loc"/ { svc=1 }
/<<<<<<   flags       = / { fl=$0 }
/<<<<<<   message     = / { if (svc) { print t, fl, $0; svc=0 } }
' | head -40
echo "=== also time span of session lines ==="
journalctl -u ModemManager --no-pager --since "2026-10-16 04:04:20" --until "2026-10-16 04:05:10" 2>/dev/null | grep -E "ModemManager\[[0-9]+\]: <(msg|wrn|err)>" | head -40
echo "=== DONE ==="
