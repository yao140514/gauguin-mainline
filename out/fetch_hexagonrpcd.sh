#!/bin/bash
cd /home/yao14/gauguin/dl
echo "=== 尝试 codeload tarball ==="
curl -fsSL --connect-timeout 10 --max-time 120 -o hexagonrpcd.tar.gz \
  https://codeload.github.com/linux-msm/hexagonrpcd/tar.gz/refs/heads/master \
  && echo TARBALL_OK && tar -tzf hexagonrpcd.tar.gz | head -30
echo "=== 尝试 iio-sensor-proxy tarball ==="
curl -fsSL --connect-timeout 10 --max-time 120 -o iio-sensor-proxy.tar.gz \
  https://codeload.github.com/hadess/iio-sensor-proxy/tar.gz/refs/heads/master \
  && echo IIO_TARBALL_OK && tar -tzf iio-sensor-proxy.tar.gz | head -20
echo FETCH_DONE
