#!/bin/bash
# 查看 MM 日志与 uim 服务，然后重启 ModemManager 并看是否发现 modem
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== systemctl status ModemManager ==="
systemctl status ModemManager --no-pager -n 15 2>&1 | tail -22
echo "=== uim 服务日志 ==="
journalctl -u gauguin-modem-uim.service -b --no-pager -n 10 2>&1 | tail -12
echo "=== MM 日志（本次启动全量尾部 60 行）==="
journalctl -u ModemManager -b --no-pager -n 60 2>&1 | tail -60
echo "=== 重启 ModemManager ==="
systemctl restart ModemManager
sleep 6
echo "=== mmcli -L ==="
mmcli -L 2>&1
echo "=== mmcli -m 0 状态 ==="
mmcli -m 0 2>&1 | grep -E "state|power|lock|Manufacturer|model|revision|equipment|own|Registr|Operator|Signal|Access tech" | head -25
echo MM_DIAG_DONE
' 2>&1
echo "SCRIPT_RC=$?"
