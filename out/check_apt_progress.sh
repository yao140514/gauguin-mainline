#!/bin/bash
ssh -o ConnectTimeout=6 -o BatchMode=yes root@192.168.0.56 '
echo "=== apt/dpkg 进程 ==="
ps aux | grep -E "apt|dpkg" | grep -v grep | head -5
echo "=== 已装? ==="
which glmark2-es2-wayland 2>/dev/null || echo NOT_YET
echo APT_PROGRESS_DONE
'
