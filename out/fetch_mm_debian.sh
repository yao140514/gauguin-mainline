#!/bin/bash
# 从 sources.debian.org 下载 ModemManager 源码文件
cd /home/yao14/gauguin/mm-src
echo "=== Debian 版本列表 ==="
curl -sL --max-time 30 "https://sources.debian.org/api/src/modemmanager/" | head -c 1500
echo
echo "=== 尝试下载 mm-broadband-modem-qmi.c ==="
for ver in "1.23.4-1" "1.23.4-2" "1.23.2-1"; do
  code=$(curl -sL --max-time 60 -o mm-broadband-modem-qmi.c -w "%{http_code}" "https://sources.debian.org/data/main/m/modemmanager/$ver/src/mm-broadband-modem-qmi.c")
  echo "ver=$ver http=$code size=$(stat -c %s mm-broadband-modem-qmi.c 2>/dev/null)"
  if [ "$code" = "200" ]; then echo "DOWNLOAD_OK $ver"; break; fi
done
head -5 mm-broadband-modem-qmi.c 2>/dev/null
echo DEBIAN_FETCH_DONE
