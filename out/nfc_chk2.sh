#!/bin/sh
echo "=== nfc0 sysfs ==="
ls -l /sys/class/nfc/nfc0/ 2>/dev/null
echo "--- uevent ---"
cat /sys/class/nfc/nfc0/device/uevent 2>/dev/null
echo "--- device name ---"
cat /sys/class/nfc/nfc0/device/name 2>/dev/null
echo "=== i2c bus num ==="
ls /sys/bus/i2c/devices/ | grep -E 'i2c-[0-9]+$' | head
echo "=== module ==="
lsmod 2>/dev/null | grep -i nci
echo "=== neard? ==="
which neard 2>/dev/null; systemctl status neard 2>/dev/null | head -4
echo "=== nfc tools ==="
which nciattach nfc-list nfc-poll 2>/dev/null
echo "=== dmesg tail ==="
dmesg | tail -15
echo "=== DONE ==="
