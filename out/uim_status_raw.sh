#!/bin/sh
# 打印完整 UIM card status 原样文本
timeout 8 qmicli -p -d qrtr://0 --uim-get-card-status 2>&1 | cat -A | head -60
