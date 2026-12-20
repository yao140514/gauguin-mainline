#!/bin/bash
echo "=== iio-sensor-proxy 3.9 是否含 ssc 支持 ==="
for f in meson.build src/accel-ssc.c src/ssc.c src/drv-ssc.c; do
  curl -sS --connect-timeout 8 --max-time 25 -o /dev/null -w "$f http=%{http_code}\n" \
    "https://gitlab.freedesktop.org/hadess/iio-sensor-proxy/-/raw/master/$f" 2>&1
done
echo "=== 仓库文件树（API） ==="
curl -sS --connect-timeout 8 --max-time 30 "https://gitlab.freedesktop.org/api/v4/projects/hadess%2Fiio-sensor-proxy/repository/tree?recursive=true&per_page=100" 2>&1 | tr ',' '\n' | grep -oE '"path":"[^"]*"' | head -60
echo "=== meson.build 中 ssc/libssc ==="
curl -sS --connect-timeout 8 --max-time 25 "https://gitlab.freedesktop.org/hadess/iio-sensor-proxy/-/raw/master/meson.build" 2>&1 | grep -niE "ssc|libssc|qmi|glib" | head -20
echo "=== 设备编译工具链 ==="
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'which gcc make meson ninja git python3 pkg-config 2>/dev/null; gcc --version 2>/dev/null | head -1; meson --version 2>/dev/null; ninja --version 2>/dev/null'
echo IIO_SSC_CHECK_DONE
