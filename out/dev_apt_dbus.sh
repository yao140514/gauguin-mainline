#!/bin/sh
echo "=== try apt install libdbus-1-dev ==="
timeout 150 apt-get install -y --no-install-recommends libdbus-1-dev 2>&1 | tail -15
echo "=== check pkg-config dbus-1 ==="
pkg-config --modversion dbus-1 2>&1
echo "=== DONE ==="
