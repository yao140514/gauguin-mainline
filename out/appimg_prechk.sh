#!/bin/sh
echo "=== uname ==="; uname -a
echo "=== df ==="; df -h / /tmp | tail -3
echo "=== fuse ==="; ls -l /dev/fuse 2>&1; grep fuse /proc/filesystems 2>/dev/null; ls /usr/lib/*/libfuse* 2>/dev/null | head -5
echo "=== libs for chromium ==="; for l in libgtk-3.so.0 libnss3.so libgbm.so.1 libasound.so.2 libxkbcommon.so.0 libX11.so.6; do printf "%-22s: " $l; ldconfig -p 2>/dev/null | grep -m1 "$l" || echo MISSING; done
echo "=== desktop dirs ==="; ls -la /home/gauguin/.local/share/applications 2>&1 | head -3; ls /usr/share/applications 2>/dev/null | head -5
echo "=== user/uid ==="; id gauguin 2>&1
echo "=== xdg ==="; which xdg-open Xwayland 2>&1; ls /usr/bin/*wayland* 2>/dev/null | head -3
echo APPIMG_PRECHK_DONE
