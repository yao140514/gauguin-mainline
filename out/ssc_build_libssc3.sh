#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
export DEBIAN_FRONTEND=noninteractive
apt-get install -y -qq --no-install-recommends protobuf-compiler 2>&1 | tail -2
protoc --version
cd /root/ssc-build/libssc
rm -rf _build
meson setup _build --prefix=/usr/local 2>&1 | tail -15
echo "SETUP_RC=$?"
ninja -C _build 2>&1 | tail -10
echo "BUILD_RC=$?"
ninja -C _build install 2>&1 | tail -10
ldconfig
find /usr/local -name "libssc*" 2>/dev/null | head -10
ls /usr/local/lib/aarch64-linux-gnu/pkgconfig/ 2>/dev/null | head
ls /usr/local/bin | grep -i ssc
echo LIB_SSC3_DONE
'
echo RC=$?
