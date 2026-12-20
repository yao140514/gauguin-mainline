#!/bin/bash
pkill -f "git clone --depth 1 https://github.com/linux-msm/hexagonrpcd" 2>/dev/null
cd /home/yao14/gauguin/dl
echo "=== API 确认 hexagonrpc ==="
curl -sS --connect-timeout 8 --max-time 30 https://api.github.com/repos/linux-msm/hexagonrpc 2>&1 | grep -E '"full_name"|"default_branch"|"description"|"message"' | head -5
echo "=== 下载 hexagonrpc v0.4.0 ==="
curl -fsSL --connect-timeout 10 --max-time 180 -o hexagonrpc-0.4.0.tar.gz \
  https://codeload.github.com/linux-msm/hexagonrpc/tar.gz/refs/tags/v0.4.0 && echo HEXAGONRPC_OK || echo HEXAGONRPC_FAIL
ls -la hexagonrpc-0.4.0.tar.gz 2>/dev/null
echo "=== 下载 iio-sensor-proxy 3.9 ==="
curl -fsSL --connect-timeout 10 --max-time 180 -o iio-sensor-proxy-3.9.tar.gz \
  https://gitlab.freedesktop.org/hadess/iio-sensor-proxy/-/archive/3.9/iio-sensor-proxy-3.9.tar.gz && echo IIO39_OK || echo IIO39_FAIL
ls -la iio-sensor-proxy-3.9.tar.gz 2>/dev/null
echo "=== 下载 aports 辅助文件 ==="
mkdir -p hexagonrpcd-aux
BASE=https://gitlab.alpinelinux.org/alpine/aports/-/raw/master/community/hexagonrpcd
for f in 10-fastrpc.rules hexagonrpcd-adsp-rootpd.initd hexagonrpcd-adsp-sensorspd.initd hexagonrpcd-sdsp.initd systemd-services.patch hexagonrpcd.pre-install; do
  curl -fsSL --connect-timeout 8 --max-time 30 -o "hexagonrpcd-aux/$f" "$BASE/$f" && echo "OK $f" || echo "FAIL $f"
done
ls -la hexagonrpcd-aux
echo FETCH_SOURCES_DONE
