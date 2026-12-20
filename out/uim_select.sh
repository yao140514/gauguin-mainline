#!/bin/sh
# 按 pmOS msm-modem-uim-selection 思路：激活 USIM 为 primary GW provisioning session
QMICLI=qmicli
STATUS=$(timeout 8 $QMICLI -p -d qrtr://0 --uim-get-card-status 2>/dev/null)
[ -n "$STATUS" ] || { echo "no uim card status"; exit 1; }
AID=$(printf '%s\n' "$STATUS" | awk '
	/Card state/ { present = ($0 ~ /present/) ? 1 : 0 }
	/Application type:/ { isusim = ($0 ~ /usim/) ? 1 : 0 }
	Application_ID_next {
		gsub(/^[ \t]+/, ""); gsub(/[ \t\r]+$/, "");
		print; exit
	}
	present && isusim && /Application ID:/ { Application_ID_next = 1 }
')
echo "USIM AID=[$AID]"
[ -n "$AID" ] || { echo "no usim aid"; exit 1; }
echo "=== change provisioning session ==="
timeout 10 $QMICLI -p -d qrtr://0 --uim-change-provisioning-session="slot=1,activate=yes,session-type=primary-gw-provisioning,aid=$AID" 2>&1 | head -6
sleep 2
echo "=== card status head ==="
timeout 8 $QMICLI -p -d qrtr://0 --uim-get-card-status 2>&1 | head -8
echo "=== set online ==="
timeout 10 $QMICLI -p -d qrtr://0 --dms-set-operating-mode=online 2>&1 | head -4
sleep 2
timeout 8 $QMICLI -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -4
