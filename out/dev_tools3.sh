#!/bin/sh
{
echo "gcc: $(command -v gcc || echo MISSING)"
echo "meson: $(command -v meson || echo MISSING) ver=$(meson --version 2>/dev/null)"
echo "ninja: $(command -v ninja || echo MISSING) ver=$(ninja --version 2>/dev/null)"
echo "pkg-config: $(command -v pkg-config || echo MISSING)"
for p in qmi-glib mbim-glib qrtr-glib glib-2.0 gio-unix-2.0 dbus-1 systemd libsystemd gudev-1.0 polkit-gobject-1; do
  v=$(pkg-config --modversion $p 2>/dev/null)
  echo "$p: ${v:-MISSING}"
done
} > /tmp/tools_out.txt 2>&1
cat /tmp/tools_out.txt
