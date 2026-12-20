#!/bin/bash
cd /home/yao14/gauguin/libssc
echo "=== 查找 No '%s' sensor available ==="
grep -rn "No '\|sensor available\|discovering sensor\|Sensor discovery" src/*.c | head -20
echo "=== ssc_sensor 发现相关的函数（数据解析/枚举） ==="
grep -n "g_debug\|g_warning" src/libssc-sensor.c | head -50
echo "=== 发现流程函数列表 ==="
grep -n "^static\|^gboolean\|^gchar\|^SSCSensor" src/libssc-sensor.c | head -60
echo LIBSS_SRC_DONE
