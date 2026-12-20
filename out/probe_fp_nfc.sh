#!/bin/sh
echo "=== uname ==="
uname -a
echo "=== /proc/device-tree top ==="
ls /proc/device-tree/
echo "=== soc@0 ==="
ls /proc/device-tree/soc@0/ 2>/dev/null | head -120
echo "=== find names ==="
find /proc/device-tree -maxdepth 5 \( -iname '*finger*' -o -iname '*goodix*' -o -iname '*fpc*' -o -iname '*nfc*' -o -iname '*nxp*' -o -iname '*pn5*' -o -iname '*sn1*' -o -iname '*st21*' -o -iname '*s3fwrn*' -o -iname '*qcom,sm*' \) 2>/dev/null
echo "=== i2c devices ==="
for d in /sys/bus/i2c/devices/*; do
  [ -e "$d/name" ] && echo "$d => $(cat "$d/name" 2>/dev/null)  modalias=$(cat "$d/modalias" 2>/dev/null)"
done
echo "=== i2c busses ==="
ls /sys/class/i2c-adapter/ 2>/dev/null
for a in /sys/class/i2c-adapter/i2c-*; do
  echo "--- $a/name: $(cat "$a/name" 2>/dev/null)"; ls "$a" | grep -E '^[0-9]+-[0-9a-f]+$' | tr '\n' ' '; echo
done
echo "=== spi devices ==="
for d in /sys/bus/spi/devices/*; do
  [ -e "$d" ] && echo "$d => $(cat "$d/modalias" 2>/dev/null)"
done
echo "=== platform devices (filter) ==="
ls /sys/bus/platform/devices/ 2>/dev/null | grep -iE 'i2c|spi|finger|nfc|goodix|fpc|qcom,|gpio|pmx|tlmm' | head -80
echo "=== dmesg filter ==="
dmesg 2>/dev/null | grep -iE 'finger|goodix|fpc|nfc|nxp|pn5[0-9]|sn220|sn100|st21|s3fwrn|focaltech' | head -60
echo "=== dmesg i2c/spi probes ==="
dmesg 2>/dev/null | grep -iE 'i2c|spi' | head -60
echo "=== firmware / sysfs hints ==="
ls /sys/firmware/devicetree/base/ 2>/dev/null | head
ls /lib/firmware/ 2>/dev/null | grep -iE 'goodix|fpc|nfc|nxp|pn5|sn1|gauguin' | head -40
echo "=== pinctrl gpio lines? ==="
ls /sys/kernel/debug/gpio 2>/dev/null && head -50 /sys/kernel/debug/gpio 2>/dev/null
echo "=== modules ==="
lsmod 2>/dev/null | head -40
echo "=== DONE ==="
