#!/bin/bash
F=/home/yao14/gauguin/dl/iio-sensor-proxy-3.9/src/accel-mount-matrix.c
echo "=== setup_mount_matrix 实现 ==="
grep -n -A30 "setup_mount_matrix" $F | head -45
echo "=== udev 属性名与格式 ==="
grep -n "ACCEL_MOUNT_MATRIX\|g_udev_device_get_property" $F | head
echo MOUNT_MATRIX_SRC_DONE
