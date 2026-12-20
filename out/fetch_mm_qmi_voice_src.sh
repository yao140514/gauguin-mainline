#!/bin/bash
# 下载 ModemManager 1.23.4 的 qmi 语音实现代码片段以分析 dial_call 参数
cd /home/yao14/gauguin
mkdir -p mm-src
if [ ! -f mm-src/mm-broadband-modem-qmi.c ]; then
  curl -sL --max-time 60 -o mm-src/mm-broadband-modem-qmi.c "https://gitlab.freedesktop.org/mobile-broadband/ModemManager/-/raw/1.23.4/src/mm-broadband-modem-qmi.c" || echo "DOWNLOAD_FAIL1"
  ls -la mm-src/mm-broadband-modem-qmi.c
fi
echo "=== dial_call 相关 ==="
grep -n "dial_call\|QMI_VOICE\|create_call" mm-src/mm-broadband-modem-qmi.c | head -30
echo FETCH_DONE
