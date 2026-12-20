#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== apt 查询 ==="
apt-cache policy iio-sensor-proxy libssc-1 libssc-dev libssc0 2>&1 | head -24
echo "=== 搜索 ssc / sensor ==="
apt-cache search libssc 2>&1 | head -10
apt-cache search iio-sensor 2>&1 | head -10
echo "=== protobuf-c 相关 ==="
apt-cache policy protobuf-c-compiler libprotobuf-c-dev libprotobuf-c1 2>&1 | head -20
echo "=== libqmi dev ==="
apt-cache policy libqmi-glib-dev 2>&1 | head -8
echo SSC_APT_DONE
' 2>&1
echo "SCRIPT_RC=$?"
