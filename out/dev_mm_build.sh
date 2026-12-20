#!/bin/sh
set -e
cd /tmp
rm -rf mm-src mm-build
tar xzf /tmp/mm-patched-1.23.4.tar.gz -C /tmp
echo "=== meson setup ==="
meson setup /tmp/mm-build /tmp/mm-src \
  --prefix=/opt/mm-patched \
  --sysconfdir=/etc \
  --localedir=/usr/share/locale \
  --libdir=lib/aarch64-linux-gnu \
  -Dintrospection=false -Dman=false -Dtests=false -Dbash_completion=false \
  -Dexamples=false -Dgtk_doc=false \
  -Dsystemd_journal=false -Dsystemd_suspend_resume=false \
  -Dudevdir=/usr/lib/udev 2>&1 | tail -40
echo "=== ninja ==="
ninja -C /tmp/mm-build -j6 2>&1 | tail -25
echo "=== result ==="
ls -l /tmp/mm-build/src/ModemManager
echo "BUILD_OK"
