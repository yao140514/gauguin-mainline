#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
set -e
export DEBIAN_FRONTEND=noninteractive
echo "=== 备份旧 iio-sensor-proxy 文件 ==="
mkdir -p /root/backup-iio-3.5
dpkg -L iio-sensor-proxy 2>/dev/null | grep -vE "^/\.$|/usr/share/doc|/usr/share/lintian" | while read f; do
  [ -f "$f" ] && { mkdir -p "/root/backup-iio-3.5$(dirname "$f")"; cp -a "$f" "/root/backup-iio-3.5$f"; }
done
ls -R /root/backup-iio-3.5 | head -20
echo "=== 卸载旧包 ==="
apt-get remove -y iio-sensor-proxy 2>&1 | tail -3
echo "=== 解压源码 ==="
cd /root/ssc-build
rm -rf iio-sensor-proxy-3.9 && tar xzf iio-sensor-proxy-3.9.tar.gz
cd iio-sensor-proxy-3.9
export PKG_CONFIG_PATH=/usr/local/lib/aarch64-linux-gnu/pkgconfig:$PKG_CONFIG_PATH
meson setup _build --prefix=/usr -Dssc-support=enabled -Dtests=false 2>&1 | tail -20
echo "SETUP_RC=$?"
ninja -C _build 2>&1 | tail -8
echo "BUILD_RC=$?"
ninja -C _build install 2>&1 | tail -12
ldconfig
systemctl daemon-reload
udevadm control --reload-rules 2>/dev/null || true
echo "=== 产物 ==="
ls -la /usr/libexec/iio-sensor-proxy /usr/bin/monitor-sensor
ls -la /usr/lib/systemd/system/iio-sensor-proxy.service
grep -n "RestrictAddressFamilies\|ExecStart" /usr/lib/systemd/system/iio-sensor-proxy.service
echo IIO39_INSTALL_DONE
'
echo RC=$?
