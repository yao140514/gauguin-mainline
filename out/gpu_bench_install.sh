#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
apt-get install -y glmark2-es2-wayland 2>&1 | tail -4
echo "=== wayland socket ==="
ls /run/user/1000/ 2>/dev/null | head -20
echo "=== glmark2 help ==="
glmark2-es2-wayland --help 2>&1 | head -40
echo GPU_BENCH_INSTALL_DONE
' 2>&1
echo "SCRIPT_RC=$?"
