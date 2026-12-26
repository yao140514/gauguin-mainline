#!/bin/bash
echo '--- device ---'
timeout 8 ssh -o ConnectTimeout=5 -o BatchMode=yes root@192.168.0.56 'uptime; ps -eo pid,stat,pcpu,etime,comm | grep -E "tar|gzip|kswapd" | head -20; tail -5 /tmp/tar.err 2>/dev/null; df -h / | tail -1' 2>&1
echo '--- wsl procs ---'
ps -eo pid,stat,pcpu,etime,cmd | grep -E 'pull_rootfs2|gzip' | grep -v grep | head -20
echo '--- io 3263 ---'
cat /proc/3263/io 2>&1 | head -8
echo '--- log head ---'
head -c 200 /home/yao14/gauguin/tmp/pull_rootfs2.log | cat -v | head -8
echo
echo '--- log tail hex ---'
tail -c 64 /home/yao14/gauguin/tmp/pull_rootfs2.log | xxd | tail -4
echo '--- log size ---'
stat -c '%s %y' /home/yao14/gauguin/tmp/pull_rootfs2.log
