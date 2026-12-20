#!/bin/bash
set -e
echo "=== libssc meson 概览 ==="
sed -n '1,80p' /home/yao14/gauguin/libssc/meson.build
ls /home/yao14/gauguin/libssc/meson_options.txt 2>/dev/null && cat /home/yao14/gauguin/libssc/meson_options.txt || true
echo "=== iio 3.9 options ==="
cat /home/yao14/gauguin/dl/iio-sensor-proxy-3.9/meson_options.txt
echo "=== 打包 libssc ==="
cd /home/yao14/gauguin
tar czf /tmp/libssc-src.tar.gz --exclude=.git --exclude=_build libssc
ls -la /tmp/libssc-src.tar.gz
echo "=== 传到设备 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'mkdir -p /root/ssc-build'
scp -o ConnectTimeout=10 /tmp/libssc-src.tar.gz /home/yao14/gauguin/dl/hexagonrpc-0.4.0.tar.gz /home/yao14/gauguin/dl/iio-sensor-proxy-3.9.tar.gz root@192.168.0.56:/root/ssc-build/
echo "=== 设备上 pkg-config 名与旧 iio-sensor-proxy 布局 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
pkg-config --list-all 2>/dev/null | grep -iE "qmi|protobuf|gudev|polkit|glib-2.0|girepository"
echo "--- systemd service ---"
cat /usr/lib/systemd/system/iio-sensor-proxy.service
echo "--- 二进制位置 ---"
dpkg -L iio-sensor-proxy | grep -E "bin|service|rules|\.so" | head
'
echo SHIP_DONE
