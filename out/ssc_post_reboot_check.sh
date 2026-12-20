#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== uptime/load ==="
date +%T; uptime; cat /proc/loadavg
echo "=== dmesg ufshcd/rcu/error ==="
dmesg | grep -iE "ufs.*(error|timeout|fail)|rcu.*stall|hung task|watchdog" | head -10
echo "=== fastrpc/sensor crash ==="
ls -la /dev/fastrpc* 2>&1
dmesg | grep -cE "sensor_process.*crash"
echo "=== pr31 build 状态 ==="
ls -la /root/ssc-build/ | head -15
ls -la /root/ssc-build/hexagonrpc-pr31/ 2>/dev/null | head -15
ls -la /root/ssc-build/hexagonrpc-pr31/_build 2>/dev/null | head -10
ls -la /var/lib/hexagonrpcd 2>/dev/null || echo "no /var/lib/hexagonrpcd"
echo "=== services ==="
systemctl status hexagonrpcd-adsp-rootpd --no-pager -l 2>&1 | head -8
echo "---"
systemctl status hexagonrpcd-adsp-sensorspd --no-pager -l 2>&1 | head -8
echo "=== 内存/根fs ==="
df -h / | tail -1
echo POST_REBOOT_CHECK_DONE
'
echo RC=$?
