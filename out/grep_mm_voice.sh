#!/bin/bash
cd /home/yao14/gauguin/mm-src
echo "=== file 里 voice/call 相关 ==="
grep -in "voice" mm-broadband-modem-qmi.c | head -30
echo "=== src 目录列表（含 voice 的文件）==="
curl -sL --max-time 30 "https://sources.debian.org/api/src/modemmanager/1.24.2-2/src/" | tr ',' '\n' | grep -iE "voice|call|qmi" | head -20
echo GREP_MM_DONE
