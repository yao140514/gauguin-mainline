#!/bin/bash
# 深入查看 rmtfs/I PA/ UIM 服务与 modem 启动时序
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== 1) rmtfs unit 与日志 ==="
systemctl cat rmtfs.service 2>/dev/null | head -30
echo "--- journal rmtfs ---"
journalctl -u rmtfs --no-pager -n 20 2>&1 | tail -25
echo "=== 2) rmtfs 进程状态 ==="
ls -l /proc/$(pgrep -o rmtfs)/fd 2>/dev/null | head -10
cat /proc/$(pgrep -o rmtfs)/cmdline 2>/dev/null | tr "\0" " "; echo
echo "=== 3) IPA dmesg ==="
dmesg | grep -iE "ipa|rmnet" | head -25
echo "=== 4) uim 脚本 ==="
cat /usr/local/sbin/gauguin-modem-uim.sh
echo "=== 5) 启动时序 ==="
systemctl show gauguin-modem-uim.service ModemManager.service rmtfs.service -p MainPID -p ExecMainStartTimestamp 2>&1 | head -12
echo DEEP_DONE
' 2>&1
echo "SCRIPT_RC=$?"
