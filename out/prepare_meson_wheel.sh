#!/bin/bash
echo "=== WSL pip 下载 meson wheel ==="
python3 -m pip --version 2>&1 | head -1
mkdir -p /tmp/meson-wheel
python3 -m pip download meson==1.6.1 --no-deps -d /tmp/meson-wheel 2>&1 | tail -3
ls -la /tmp/meson-wheel
W=$(ls /tmp/meson-wheel/meson-*.whl 2>/dev/null | head -1)
if [ -n "$W" ]; then
  scp -o ConnectTimeout=10 "$W" root@192.168.0.56:/root/ssc-build/ && echo WHEEL_SENT
fi
echo "=== 设备端安装新 meson 并编译 hexagonrpc ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
cd /root/ssc-build
ls -la
export DEBIAN_FRONTEND=noninteractive
apt-get install -y -qq --no-install-recommends python3-pip 2>&1 | tail -2
W=$(ls /root/ssc-build/meson-*.whl 2>/dev/null | head -1)
if [ -n "$W" ]; then
  python3 -m pip install --break-system-packages --no-index "$W" 2>&1 | tail -2
fi
echo "meson: $(meson --version 2>&1)"
echo "=== 解压 hexagonrpc ==="
tar xzf hexagonrpc-0.4.0.tar.gz
cd hexagonrpc-0.4.0
meson setup _build --prefix=/usr/local 2>&1 | tail -15
ninja -C _build 2>&1 | tail -8
echo HEXAGONRPC_BUILD_RC=$?
ls -la _build/hexagonrpcd/hexagonrpcd 2>&1
'
echo PREPARE_DONE
