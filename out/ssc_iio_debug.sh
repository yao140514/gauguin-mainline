#!/bin/bash
echo "=== 3.9 drivers.c 中 SSC 部分 ==="
grep -n -i "ssc" /home/yao14/gauguin/dl/iio-sensor-proxy-3.9/src/drivers.c | head -30
echo "=== drv-ssc-accel.c probe ==="
grep -n -A25 "probe" /home/yao14/gauguin/dl/iio-sensor-proxy-3.9/src/drv-ssc-accel.c | head -60
echo "=== 设备上 debug 运行 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
timeout 12 env G_MESSAGES_DEBUG=all /usr/libexec/iio-sensor-proxy 2>&1 | head -40
'
echo SSC_IIO_DEBUG_DONE
