#!/bin/bash
cd /home/yao14/gauguin/dl/tqftpserv-src
grep -n "READONLY_MODEM_PATH\|READONLY_PATH\|READONLY_VENDOR\|translate_readonly\|READWRITE" tqftpserv.c | head -30
echo "=== 相关上下文 ==="
L=$(grep -n "READONLY_MODEM_PATH" tqftpserv.c | head -1 | cut -d: -f1)
sed -n "$((L-30)),$((L+40))p" tqftpserv.c
echo MAIN_VIEW_DONE
