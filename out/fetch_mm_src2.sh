#!/bin/bash
# 从 Ubuntu 源码包获取 ModemManager 1.23.4 源码（或 git clone）
cd /home/yao14/gauguin/mm-src
if [ ! -f mm-broadband-modem-qmi.c ] || [ $(stat -c %s mm-broadband-modem-qmi.c) -lt 100000 ]; then
  rm -f mm-broadband-modem-qmi.c
  echo "尝试 Ubuntu 源码包..."
  curl -sL --max-time 120 -o mm.tar.xz "http://archive.ubuntu.com/ubuntu/pool/main/m/modemmanager/modemmanager_1.23.4.orig.tar.xz" || echo DL_FAIL
  ls -la mm.tar.xz 2>/dev/null
  if [ -f mm.tar.xz ]; then
    tar xJf mm.tar.xz 2>/dev/null && echo EXTRACT_OK
    ls -d ModemManager-* 2>/dev/null
  fi
fi
find . -name "mm-broadband-modem-qmi.c" | head -3
echo SRC2_FETCH_DONE
