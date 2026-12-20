#!/bin/sh
echo "=== uname ==="
uname -a
echo "=== model ==="
tr '\0' ' ' < /proc/device-tree/model; echo
echo "=== soc@0 nodes ==="
ls /proc/device-tree/soc@0/ 2>/dev/null
echo "=== grep cam/cci in dt ==="
ls /proc/device-tree/soc@0/ 2>/dev/null | grep -iE 'cam|cci|vfe|csid|csiphy|isp|i2c'
echo "=== i2c devices ==="
for d in /sys/bus/i2c/devices/*; do
  n=$(cat $d/name 2>/dev/null)
  echo "$d -> $n"
done
echo "=== platform devices grep cam/cci ==="
ls /sys/bus/platform/devices/ | grep -iE 'cam|cci|vfe|csid|csiphy|isp|1c4|5c1|camcc'
echo "=== dmesg cam ==="
dmesg | grep -iE 'camss|camcc|cci|ov[0-9]|imx|s5k|gc[0-9]|hi8|ov02|csiphy|csid|vfe|kd-chipler|cam' | head -150
echo "=== modules ==="
lsmod | grep -iE 'cam|ov|imx|s5k|gc|video|v4l' 
echo "=== /dev/video* ==="
ls -l /dev/video* /dev/media* /dev/v4l* 2>/dev/null
echo "=== cmdline ==="
cat /proc/cmdline
