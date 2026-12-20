#!/bin/bash
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== qmicli --help-uim ==="
qmicli --help-uim 2>&1 | head -70
echo "=== qrtr 完整服务里 64 / 69 / DMS / NAS ==="
qrtr-lookup 2>/dev/null | grep -iE "registry|locator|DMS|Device Management|WLAN|Network Access|69| 64 " | head -15
echo "=== qrtr-lookup 总数 ==="
qrtr-lookup 2>/dev/null | wc -l
echo UIM_HELP_DONE
' 2>&1
echo "SCRIPT_RC=$?"
