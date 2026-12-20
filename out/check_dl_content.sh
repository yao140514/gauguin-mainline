#!/bin/bash
cd /home/yao14/gauguin/mm-src
echo "=== mm.tar.xz 内容 ==="
cat mm.tar.xz | head -5
echo
echo "=== mm-broadband-modem-qmi.c 内容 ==="
head -20 mm-broadband-modem-qmi.c
echo
echo "=== 尝试 https 的 ubuntu 源 ==="
curl -sL --max-time 60 -o mm2.tar.xz "https://archive.ubuntu.com/ubuntu/pool/main/m/modemmanager/modemmanager_1.23.4.orig.tar.xz" -w "http=%{http_code} size=%{size_download}\n"
file mm2.tar.xz 2>/dev/null
echo DL_CHECK_DONE
