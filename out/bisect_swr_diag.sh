#!/bin/bash
# variant B 运行时诊断：uptime/负载/进程 + 音频相关 dmesg
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== uptime/load ==="
uptime; cat /proc/loadavg
echo "=== top cpu procs ==="
ps -eo pid,pcpu,stat,comm --sort=-pcpu | head -15
echo "=== dmesg audio keywords ==="
dmesg | grep -iE "swr|soundwire|macro|wcd937|lpass-q6|q6afe|wsa" | tail -50
echo "=== dmesg errors/warnings (tail) ==="
dmesg | grep -iE "err|warn|fail|timeout|watchdog" | tail -25
' 2>&1
echo "DIAG_DONE"
