#!/bin/sh
echo "=== snd fds ==="
ls -l /proc/*/fd/* 2>/dev/null | grep -E '/dev/snd' | head -30
echo "=== pcm status ==="
for f in /proc/asound/card0/pcm0p/sub0/status /proc/asound/card0/pcm0c/sub0/status; do echo "-- $f"; cat $f 2>&1; done
echo "=== dmesg lines last 30 (all) ==="
dmesg | tail -30
echo "=== dmesg all q6 lines ==="
dmesg | grep -iE 'q6adm|q6routing|q6asm|q6afe|ASoC|apr|soundwire|wcd937' | tail -50
echo "=== debugfs roots ==="
ls /sys/kernel/debug/ | head -40
ls /sys/kernel/debug/asoc/*/ 2>/dev/null | head -20
echo "=== asoc card state file ==="
cat "/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G/MultiMedia1/state" 2>&1 | head
