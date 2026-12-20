#!/bin/bash
# WSL 侧下载 libdbus-1-dev arm64 deb（与设备版本匹配）
U=http://ports.ubuntu.com/ubuntu-ports/pool/main/d/dbus/
curl -sS -m 30 "$U" -o /tmp/dbus_index.html
grep -oE 'libdbus-1-dev_[^"]+_arm64\.deb' /tmp/dbus_index.html | sort -u | tail -8
echo "--- also libdbus-1-3 versions ---"
grep -oE 'libdbus-1-3_[^"]+_arm64\.deb' /tmp/dbus_index.html | sort -u | tail -5
