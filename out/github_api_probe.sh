#!/bin/bash
echo "=== GitHub API 仓库信息 ==="
curl -sS --connect-timeout 8 --max-time 30 https://api.github.com/repos/linux-msm/hexagonrpcd 2>&1 | grep -E '"default_branch"|"full_name"|"message"' | head -5
echo "=== 试 main 分支 meson.build ==="
curl -sS --connect-timeout 8 --max-time 30 -o /tmp/hx_main_meson.txt -w "http=%{http_code} size=%{size_download}\n" \
  https://raw.githubusercontent.com/linux-msm/hexagonrpcd/main/meson.build 2>&1
head -5 /tmp/hx_main_meson.txt 2>/dev/null
echo "=== 试 master 分支 meson.build ==="
curl -sS --connect-timeout 8 --max-time 30 -o /tmp/hx_master_meson.txt -w "http=%{http_code} size=%{size_download}\n" \
  https://raw.githubusercontent.com/linux-msm/hexagonrpcd/master/meson.build 2>&1
head -5 /tmp/hx_master_meson.txt 2>/dev/null
echo "=== gitlab iio-sensor-proxy 可达性 ==="
curl -sS --connect-timeout 8 --max-time 30 -o /tmp/iio_meson.txt -w "http=%{http_code} size=%{size_download}\n" \
  https://gitlab.freedesktop.org/hadess/iio-sensor-proxy/-/raw/master/meson.build 2>&1
head -5 /tmp/iio_meson.txt 2>/dev/null
echo "=== 设备 sensor crash 复查 ==="
sleep 45
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'uptime; echo crash_count=$(dmesg | grep -cE "sensor_process.*crash"); dmesg | grep -iE "sensor_process" | tail -3'
echo API_PROBE_DONE
