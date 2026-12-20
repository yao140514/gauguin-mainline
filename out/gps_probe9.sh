#!/bin/sh
# 重试 ModemManager 启用 GPS（modem 已稳定注册）
echo "=== status before ==="
mmcli -m 0 --location-status 2>&1
echo "=== enable gps-nmea ==="
mmcli -m 0 --location-enable-gps-nmea 2>&1
echo "=== enable gps-raw ==="
mmcli -m 0 --location-enable-gps-raw 2>&1
echo "=== status after ==="
mmcli -m 0 --location-status 2>&1
echo "=== location-get ==="
mmcli -m 0 --location-get 2>&1
echo "=== monitor 25s ==="
timeout 25 mmcli -m 0 --location-monitor 2>&1
echo "=== MM journal tail ==="
journalctl -u ModemManager --no-pager -n 15 2>&1 | tail -16
echo "=== DONE ==="
