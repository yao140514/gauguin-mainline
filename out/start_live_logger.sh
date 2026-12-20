#!/bin/sh
# 启动 dmesg -w 实时落盘（行缓冲）+ 周期 sync
rm -f /root/kmsg_live.log
setsid sh -c 'stdbuf -oL dmesg -w >> /root/kmsg_live.log 2>&1' >/dev/null 2>&1 &
setsid sh -c 'while :; do sync; sleep 2; done' >/dev/null 2>&1 &
echo "started: $(pgrep -f 'dmesg -w' | head -1)"
sleep 1
wc -l /root/kmsg_live.log 2>/dev/null
