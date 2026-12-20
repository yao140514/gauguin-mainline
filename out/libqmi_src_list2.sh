#!/bin/bash
echo "=== libqmi src 文件列表 ==="
curl -sL --max-time 30 "https://sources.debian.org/api/src/libqmi/1.36.0-1/src/" | tr ',' '\n' | grep '"name"' | head -60
echo LIST4_DONE
