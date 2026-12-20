#!/bin/bash
echo "=== 网络检查 ==="
curl -sI --connect-timeout 8 https://github.com | head -1 || echo GITHUB_UNREACHABLE
curl -sI --connect-timeout 8 https://gitlab.freedesktop.org | head -1 || echo GITLAB_UNREACHABLE
cd /home/yao14/gauguin
if [ ! -d hexagonrpcd ]; then
  git clone --depth 1 https://github.com/linux-msm/hexagonrpcd.git 2>&1 | tail -3
fi
ls hexagonrpcd 2>/dev/null | head
if [ ! -d iio-sensor-proxy ]; then
  git clone --depth 1 https://gitlab.freedesktop.org/hadess/iio-sensor-proxy.git 2>&1 | tail -3
fi
ls iio-sensor-proxy 2>/dev/null | head
echo "=== iio-sensor-proxy ssc 支持? ==="
grep -ril "ssc" /home/yao14/gauguin/iio-sensor-proxy --include="*.c" --include="*.h" --include="*.build" --include="meson*" 2>/dev/null | head
echo "=== 构建进度 ==="
tail -3 /home/yao14/gauguin/out/build-fastrpc.log
echo NET_CLONE_DONE
