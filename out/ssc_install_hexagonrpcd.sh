#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
set -x
cd /root/ssc-build/hexagonrpc-0.4.0
ninja -C _build install 2>&1 | tail -8
ldconfig
which hexagonrpcd; ls -la /usr/local/bin/hexagonrpcd /usr/local/lib/aarch64-linux-gnu/libhexagonrpc* 2>&1
echo "=== device-tree model/compatible ==="
tr "\0" " " < /proc/device-tree/model; echo
tr "\0" "\n" < /proc/device-tree/compatible
set +x
'
echo RC=$?
