#!/bin/sh
echo "=== dmesg nfc ==="
dmesg | grep -iE 'nfc|nxp|nci' | head -20
echo "=== i2c8 bus ==="
ls -d /sys/bus/i2c/devices/i2c-8 2>/dev/null && ls /sys/bus/i2c/devices/8-* 2>/dev/null
echo "=== nfc class ==="
ls -l /sys/class/nfc/ 2>/dev/null || echo "no /sys/class/nfc"
echo "=== nfc devices ==="
ls /sys/bus/nfc/devices/ 2>/dev/null || echo "no nfc bus"
echo "=== i2c drivers ==="
ls /sys/bus/i2c/drivers/ 2>/dev/null | grep -iE 'nxp|nfc' || echo "no nxp i2c driver"
echo "=== i2c8 status ==="
cat /sys/bus/i2c/devices/i2c-8/name 2>/dev/null
echo "=== DONE ==="
