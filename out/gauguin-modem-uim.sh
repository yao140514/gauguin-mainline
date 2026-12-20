#!/bin/sh
# 激活 USIM 的 primary GW provisioning session。
# 主线 Linux 上没有 Android RIL 做这件事，缺少它 ModemManager 会报
# "GW primary session index unknown" 并把 modem 误判为 sim-missing。
# 思路来自 postmarketOS msm-modem-uim-selection。
QMICLI="qmicli -p -d qrtr://0"
log() { echo "gauguin-uim: $*"; }

i=0
while [ $i -lt 60 ]; do
	if $QMICLI --dms-get-operating-mode >/dev/null 2>&1; then
		break
	fi
	i=$((i + 1))
	sleep 1
done
$QMICLI --dms-get-operating-mode >/dev/null 2>&1 || { log "DMS 不可用"; exit 1; }

# 触发 UIM 上电/应用初始化（可能返回 NoEffect，可忽略）
$QMICLI --uim-sim-power-on=1 >/dev/null 2>&1

# 等 USIM 应用出现并拿到 AID（最多 40 秒）
AID=""
i=0
while [ $i -lt 40 ]; do
	STATUS=$($QMICLI --uim-get-card-status 2>/dev/null)
	AID=$(printf '%s\n' "$STATUS" | awk '
		/Card state/ { present = ($0 ~ /present/) ? 1 : 0 }
		/Application type:/ { isusim = ($0 ~ /usim/) ? 1 : 0 }
		want {
			gsub(/^[ \t\r]+/, ""); gsub(/[ \t\r]+$/, "");
			print; exit
		}
		present && isusim && /Application ID:/ { want = 1 }
	')
	[ -n "$AID" ] && break
	sleep 1
	i=$((i + 1))
done
[ -n "$AID" ] || { log "未找到 USIM AID"; exit 1; }
log "USIM AID $AID"

$QMICLI --uim-change-provisioning-session="slot=1,activate=yes,session-type=primary-gw-provisioning,aid=$AID"
