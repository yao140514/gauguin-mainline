#!/bin/bash
# 尝试 uim-reset 等 UIM 侧操作后看 DMS online 是否变化 + 看 MM 日志
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== 1) uim-reset ==="
qmicli -p -d qrtr://0 --uim-reset 2>&1; echo "rc=$?"
sleep 2
echo "=== 2) 重新做 uim 会话 ==="
sh /usr/local/sbin/gauguin-modem-uim.sh 2>&1
echo "=== 3) 再试 online ==="
qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1
echo "=== 4) MM 最近日志 ==="
journalctl -u ModemManager --no-pager -n 15 2>&1 | tail -18
echo "=== 5) mmcli -m 0 状态行 ==="
mmcli -m 0 2>&1 | grep -E "state|power|lock" | head -6
echo UIM_RESET_TEST_DONE
' 2>&1
echo "SCRIPT_RC=$?"
