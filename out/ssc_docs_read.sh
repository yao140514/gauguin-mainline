#!/bin/bash
echo "=== libssc 目录 ==="
ls -la /home/yao14/gauguin/libssc 2>&1 | head -40
echo "=== README ==="
head -120 /home/yao14/gauguin/libssc/README.md 2>/dev/null
echo "=== docs 列表 ==="
find /home/yao14/gauguin/libssc -maxdepth 2 -iname "*.md" -o -maxdepth 2 -iname "*.rst" 2>/dev/null | head -20
echo "=== 设备在线? ==="
ssh -o ConnectTimeout=5 -o BatchMode=yes root@192.168.0.56 'uptime; uname -r; echo SSH_ONLINE' 2>&1 | tail -3
echo DOCS_DONE
