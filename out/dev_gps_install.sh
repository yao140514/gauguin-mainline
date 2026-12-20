#!/bin/sh
# 安装 qmi-loc-gan 并先用 20s 手动测试（MM 运行中）
set -e
install -m 755 /tmp/qmi-loc-gan.py /usr/local/bin/qmi-loc-gan.py
install -m 755 /tmp/gpsfix /usr/local/bin/gpsfix
install -m 644 /tmp/qmi-loc-gan.service /etc/systemd/system/qmi-loc-gan.service
echo "=== manual test 20s (MM running) ==="
timeout 20 python3 -u /usr/local/bin/qmi-loc-gan.py 2>&1 | head -30 || true
echo "=== fix.json after test ==="
cat /run/qmi-loc/fix.json 2>&1
echo
echo "=== DONE ==="
