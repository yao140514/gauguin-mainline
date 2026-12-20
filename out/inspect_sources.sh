#!/bin/bash
cd /home/yao14/gauguin/dl
rm -rf hexagonrpc-0.4.0 iio-sensor-proxy-3.9
tar -xzf hexagonrpc-0.4.0.tar.gz
tar -xzf iio-sensor-proxy-3.9.tar.gz
echo "=== hexagonrpc 文件树 ==="
find hexagonrpc-0.4.0 -maxdepth 3 -type f | grep -v "/.git" | sort | head -80
echo "=== hexagonrpc README ==="
sed -n '1,120p' hexagonrpc-0.4.0/README.md 2>/dev/null
echo "=== meson_options ==="
cat hexagonrpc-0.4.0/meson_options.txt 2>/dev/null || cat hexagonrpc-0.4.0/meson.options 2>/dev/null
echo "=== initd: adsp-rootpd ==="
cat hexagonrpcd-aux/hexagonrpcd-adsp-rootpd.initd
echo "=== initd: adsp-sensorspd ==="
cat hexagonrpcd-aux/hexagonrpcd-adsp-sensorspd.initd
echo "=== systemd-services.patch ==="
cat hexagonrpcd-aux/systemd-services.patch
echo "=== 10-fastrpc.rules / pre-install ==="
cat hexagonrpcd-aux/10-fastrpc.rules; cat hexagonrpcd-aux/hexagonrpcd.pre-install
echo INSPECT_DONE
