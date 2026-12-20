#!/bin/bash
cd /home/yao14/gauguin/dl/iio-sensor-proxy-3.9
echo "=== drivers.c 全文（前 220 行） ==="
sed -n '1,220p' src/drivers.c
echo "=== drv-ssc-accel.c ==="
sed -n '1,120p' src/drv-ssc-accel.c
echo READ_IIO_SSC_DONE
