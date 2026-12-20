#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== wayland socket ==="
ls /run/user/1000/wayland* 2>/dev/null
echo "=== glmark2-es2-wayland --off-screen ==="
timeout 180 runuser -u gauguin -- env XDG_RUNTIME_DIR=/run/user/1000 WAYLAND_DISPLAY=wayland-0 glmark2-es2-wayland --off-screen 2>&1 | tail -30
echo GLMARK_RUN_DONE
' 2>&1
echo "SCRIPT_RC=$?"
