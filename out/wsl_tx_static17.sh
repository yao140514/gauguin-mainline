#!/bin/bash
A=/home/yao14/gauguin/ack/android_kernel_xiaomi_gauguin-lineage-24.0
C=$A/techpack/audio/soc/swr-mstr-ctrl.c
H=$A/techpack/audio/soc/swrm_registers.h
echo "=== slvdev_datapath_control ==="
grep -n "slvdev_datapath_control\|datapath_control" $C | head -10
echo "=== header 170-235 ==="
sed -n '170,235p' $H
echo "=== vendor hctrl write region 1395-1420 ==="
sed -n '1390,1425p' $C
echo "=== done ==="
