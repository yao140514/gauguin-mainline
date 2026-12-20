#!/bin/bash
set -e
bash /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/binfmt_reg.sh || true
R=/home/yao14/gauguin/ubuntu/root
for d in proc sys dev dev/pts; do mountpoint -q $R/$d || sudo mount --bind /$d $R/$d; done
sudo mkdir -p $R/root/ssc-build
sudo rm -rf $R/root/ssc-build/libssc $R/root/ssc-build/iio-sensor-proxy-3.9
sudo cp -a /home/yao14/gauguin/libssc $R/root/ssc-build/libssc
sudo tar xzf /home/yao14/gauguin/dl/iio-sensor-proxy-3.9.tar.gz -C $R/root/ssc-build
sudo rm -rf $R/root/ssc-build/libssc/_build $R/root/ssc-build/iio-sensor-proxy-3.9/_build
sudo chroot $R /bin/bash -c '
export DEBIAN_FRONTEND=noninteractive
pip3 install --break-system-packages --no-cache-dir meson==1.6.1 > /tmp/pip.log 2>&1; echo PIP_RC=$?; meson --version
apt-get remove -y iio-sensor-proxy > /tmp/rmiio.log 2>&1; echo RMIIO_RC=$?
cd /root/ssc-build/libssc && rm -rf _build
meson setup _build --prefix=/usr/local > /tmp/libssc.log 2>&1; echo LS_SETUP=$?
tail -3 /tmp/libssc.log
ninja -C _build >> /tmp/libssc.log 2>&1; echo LS_BUILD=$?
ninja -C _build install >> /tmp/libssc.log 2>&1; echo LS_INST=$?
ldconfig
cd /root/ssc-build/iio-sensor-proxy-3.9 && rm -rf _build
export PKG_CONFIG_PATH=/usr/local/lib/aarch64-linux-gnu/pkgconfig:$PKG_CONFIG_PATH
meson setup _build --prefix=/usr -Dssc-support=enabled -Dtests=false > /tmp/iio39.log 2>&1; echo IIO_SETUP=$?
ninja -C _build >> /tmp/iio39.log 2>&1; echo IIO_BUILD=$?
ninja -C _build install >> /tmp/iio39.log 2>&1; echo IIO_INST=$?
ldconfig
RR=/usr/lib/udev/rules.d/80-iio-sensor-proxy.rules
if [ -f $RR ]; then cp $RR ${RR}.bak; sed -i "s/\"ssc-light ssc-compass\"/\"ssc-light ssc-compass ssc-accel ssc-proximity\"/g" $RR; grep -n fastrpc $RR; fi
ls -la /usr/libexec/iio-sensor-proxy /usr/bin/monitor-sensor /usr/local/bin/ssccli 2>&1 | head -6
echo SSC_BUILD_STEP_DONE
'
echo SSC_BUILD_DONE
