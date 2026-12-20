#!/bin/bash
# 移动网络现状检查（只读）
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== 1) ModemManager ==="
mmcli -L 2>&1
echo "--- mmcli -m 0 ---"
mmcli -m 0 2>&1 | head -45
echo "=== 2) uim 服务 ==="
systemctl status gauguin-modem-uim.service --no-pager -n 8 2>&1 | tail -14
echo "=== 3) rmtfs / 进程 ==="
ps aux | grep -E "rmtfs|ModemManager" | grep -v grep
echo "=== 4) qrtr 服务 ==="
qrtr-lookup 2>&1 | head -30
echo "=== 5) 网络接口 ==="
ip -br link
echo "=== 6) 内核 modem 相关 dmesg（尾部）==="
dmesg | grep -iE "ipa|rmnet|mhi|qmi|glink|smem|modem|subsys" | tail -30
echo CHECK_DONE
' 2>&1
echo "SCRIPT_RC=$?"
