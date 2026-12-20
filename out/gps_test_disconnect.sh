#!/bin/sh
# 在补丁版 MM 下：测试断开数据承载/关闭 3gpp 定位后启用 GPS 是否成功
echo "=== current status ==="
mmcli -m 0 --location-status 2>&1 | head -8
echo "=== disconnect bearer ==="
mmcli -m 0 --simple-disconnect 2>&1
sleep 2
mmcli -m 0 2>&1 | grep -E "state:|access tech" | head -3
echo "=== enable gps-nmea ==="
mmcli -m 0 --location-enable-gps-nmea 2>&1
echo "=== enable gps-raw ==="
mmcli -m 0 --location-enable-gps-raw 2>&1
echo "=== status ==="
mmcli -m 0 --location-status 2>&1 | head -8
echo "=== DONE ==="
