#!/bin/sh
# 检查设备编译环境与 dev 包
echo "=== tools ==="
for t in gcc cc make meson ninja pkg-config git python3 dpkg apt-get; do command -v $t 2>&1; done
echo "=== dev packages ==="
dpkg -l 2>/dev/null | awk '/^ii/ {print $2, $3}' | grep -E "^(gcc|libc6-dev|make|meson|ninja|pkg-config|libglib2.0-dev|libmbim|libqmi|libqrtr|libgudev|libpolkit|libsystemd-dev|libxml2-dev|gobject-introspection|libxslt|libgirepository|libidn|libudev|qmi-proxy)" | head -30
echo "=== qmi-proxy running? ==="
ps aux 2>/dev/null | grep -E "qmi-proxy|ModemManager" | grep -v grep
echo "=== apt connectivity test ==="
timeout 15 apt-get -s install ninja-build 2>&1 | tail -5
echo "=== DONE ==="
