#!/bin/bash
# 等 iio-sensor-proxy 的加速度计就绪（Phosh 启动前调用，避免误判"无加速度计"→手动旋转）
for i in $(seq 1 40); do
    v=$(busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer 2>/dev/null || true)
    if [ "$v" = "b true" ]; then echo "wait-iio-accel: ready"; exit 0; fi
    sleep 2
done
echo "wait-iio-accel: timeout"
exit 0
