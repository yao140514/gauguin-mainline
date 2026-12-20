#!/bin/sh
echo "=== tools ==="
for t in gcc meson ninja pkg-config; do printf "%s: " $t; command -v $t 2>/dev/null || echo MISSING; done
meson --version 2>/dev/null
ninja --version 2>/dev/null
echo "=== pkg-config deps ==="
for p in glib-2.0 gio-2.0 gio-unix-2.0 gudev-1.0 libqmi-glib libmbim-glib polkit-gobject-1 libsystemd gobject-introspection-1.0 libxml-2.0; do
  printf "%s: " $p; pkg-config --modversion $p 2>/dev/null || echo MISSING
done
echo "=== disk space ==="
df -h /root /tmp | tail -3
echo "=== mem ==="
free -m | head -2
echo "=== DONE ==="
