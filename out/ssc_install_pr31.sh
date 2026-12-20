#!/bin/bash
set -e
scp -o ConnectTimeout=10 /home/yao14/gauguin/dl/hexagonrpc-pr31.tar.gz root@192.168.0.56:/root/ssc-build/
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
set -e
cd /root/ssc-build
rm -rf hexagonrpc-pr31 && mkdir hexagonrpc-pr31
tar xzf hexagonrpc-pr31.tar.gz -C hexagonrpc-pr31 --strip-components=1
cd hexagonrpc-pr31
grep -n "^project" meson.build
meson setup _build --prefix=/usr/local 2>&1 | tail -8
ninja -C _build 2>&1 | tail -4
echo "BUILD_RC=$?"
ls -la _build/hexagonrpcd/hexagonrpcd
[ -f /usr/local/bin/hexagonrpcd ] && [ ! -f /usr/local/bin/hexagonrpcd.bak-0.4.0 ] && cp /usr/local/bin/hexagonrpcd /usr/local/bin/hexagonrpcd.bak-0.4.0
ninja -C _build install 2>&1 | tail -6
ldconfig
ls -la /usr/local/bin/hexagonrpcd*
mkdir -p /var/lib/hexagonrpcd/overlay
chown -R fastrpc:fastrpc /var/lib/hexagonrpcd
/usr/local/bin/hexagonrpcd -h 2>&1 | head -20
echo PR31_INSTALL_DONE
'
echo RC=$?
