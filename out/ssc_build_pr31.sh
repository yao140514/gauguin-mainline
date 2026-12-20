#!/bin/bash
set -e
scp -o ConnectTimeout=10 /home/yao14/gauguin/dl/hexagonrpc-pr31.tar.gz root@192.168.0.56:/root/ssc-build/
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
cd /root/ssc-build
rm -rf hexagonrpc-pr31
mkdir hexagonrpc-pr31
tar xzf hexagonrpc-pr31.tar.gz -C hexagonrpc-pr31 --strip-components=1
cd hexagonrpc-pr31
head -5 meson.build
rm -rf _build
meson setup _build --prefix=/usr/local 2>&1 | tail -12
ninja -C _build 2>&1 | tail -6
echo "=== 备份旧二进制并安装 ==="
[ -f /usr/local/bin/hexagonrpcd ] && cp /usr/local/bin/hexagonrpcd /usr/local/bin/hexagonrpcd.bak-0.4.0
ninja -C _build install 2>&1 | tail -8
ldconfig
ls -la /usr/local/bin/hexagonrpcd
mkdir -p /var/lib/hexagonrpcd/overlay /var/lib/hexagonrpcd/overlay-root
chown -R fastrpc:fastrpc /var/lib/hexagonrpcd
chown -R fastrpc:fastrpc /usr/share/qcom/sm7225/Xiaomi/gauguin/sensors/registry
chmod -R g+w /usr/share/qcom/sm7225/Xiaomi/gauguin/sensors/registry
echo PR31_BUILD_DONE
'
echo RC=$?
