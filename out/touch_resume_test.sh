#!/bin/sh
# 触摸唤醒恢复时间实测：DPMS off → 等 3s → DPMS on，观察 dmesg
D=/sys/class/drm/card1-DSI-1/dpms
LOG=/root/touch_resume_test.log

echo "=== $(date +%T) 开始 ===" > $LOG
echo "off" > $D
sleep 3
echo "on" > $D
sleep 3

echo "--- dmesg 唤醒相关 ---" >> $LOG
dmesg | tail -60 | grep -iE "fast path|scanning|bring-up retry|resume|DSI pre_enable" >> $LOG
cat $LOG
