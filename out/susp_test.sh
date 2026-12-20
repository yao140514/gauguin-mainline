#!/bin/sh
LOG=/tmp/susp.log
: > $LOG

echo "=== before ===" >> $LOG
uname -rv >> $LOG 2>&1
echo -n "mem_sleep: " >> $LOG; cat /sys/power/mem_sleep >> $LOG 2>&1
echo -n "pm_test: " >> $LOG; cat /sys/power/pm_test >> $LOG 2>&1

# 记录当前 dmesg 最后一行，方便后来只取新增部分
LINES=$(dmesg | wc -l)
echo "dmesg lines before: $LINES" >> $LOG

echo devices > /sys/power/pm_test
echo mem > /sys/power/state 2>>$LOG
echo "suspend rc=$?" >> $LOG
echo none > /sys/power/pm_test

echo "=== after: new dmesg ===" >> $LOG
dmesg | tail -n +$((LINES + 1)) >> $LOG 2>&1
echo "=== DONE ===" >> $LOG
