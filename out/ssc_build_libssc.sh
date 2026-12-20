#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
cd /root/ssc-build
rm -rf libssc && tar xzf libssc-src.tar.gz
cd libssc
rm -rf _build
echo "=== meson setup libssc ==="
meson setup _build --prefix=/usr/local 2>&1 | tail -25
echo "=== ninja ==="
ninja -C _build 2>&1 | tail -15
echo "NINJA_RC=$?"
echo "=== install ==="
ninja -C _build install 2>&1 | tail -10
ldconfig
echo "=== 安装产物 ==="
find /usr/local -name "libssc*" -o -name "ssc.pc" -o -name "*libssc*" 2>/dev/null | head -20
ls /usr/local/lib/aarch64-linux-gnu/pkgconfig/ 2>/dev/null | head
which ssc 2>/dev/null; ls /usr/local/bin 2>/dev/null
echo LIB_SSC_BUILD_DONE
'
echo RC=$?
