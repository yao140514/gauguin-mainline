#!/bin/sh
# 启动 dmesg 落盘循环（每秒写一次并 sync），等崩溃重启后读 /root/kmsg_last.log
echo "=== sysctls ==="
cat /proc/sys/kernel/panic 2>/dev/null; cat /proc/sys/kernel/panic_on_oops 2>/dev/null
rm -f /root/kmsg_last.log
setsid sh -c 'while :; do dmesg | tail -60 > /root/kmsg_last.log.tmp; mv /root/kmsg_last.log.tmp /root/kmsg_last.log; sync; sleep 1; done' >/dev/null 2>&1 &
echo "logger started: $(pgrep -f kmsg_last.log | head -1)"
sleep 1
tail -2 /root/kmsg_last.log 2>/dev/null | head -3
