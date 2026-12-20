#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== ModemManager 本次启动全量日志（前 60 行，含时间戳）==="
journalctl -b -o short-iso --no-pager 2>/dev/null | grep "ModemManager" | head -60
echo ====
echo "=== gauguin-modem-uim 日志 ==="
journalctl -b -o short-iso --no-pager 2>/dev/null | grep -E "gauguin-modem-uim|gauguin-uim" | head -10
echo BOOT_MM_TIMELINE_DONE
' 2>&1
echo "SCRIPT_RC=$?"
