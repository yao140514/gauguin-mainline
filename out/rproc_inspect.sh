#!/bin/bash
# 查看 rproc-start、tqftpserv 状态、remoteproc 编号
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== rproc-start ==="
cat /usr/local/bin/rproc-start 2>&1
echo "=== tqftpserv 状态 ==="
systemctl is-active tqftpserv 2>&1; ps aux | grep -E "tqftpserv" | grep -v grep
echo "=== remoteproc 映射 ==="
for r in /sys/class/remoteproc/remoteproc*; do echo "$r: name=$(cat $r/name 2>/dev/null) state=$(cat $r/state 2>/dev/null)"; done
echo "=== dmesg 里 modem 重启用过什么接口 ==="
ls -la /sys/bus/platform/drivers/qcom-q6v5-pas/ 2>/dev/null | head
echo RPROC_DONE
' 2>&1
echo "SCRIPT_RC=$?"
