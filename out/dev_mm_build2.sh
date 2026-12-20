#!/bin/sh
set -e
cd /tmp
rm -rf /tmp/mm-build
echo "=== meson setup ==="
meson setup /tmp/mm-build /tmp/mm-src \
  --prefix=/opt/mm-patched \
  --sysconfdir=/etc \
  --localedir=/usr/share/locale \
  --libdir=lib/aarch64-linux-gnu \
  -Dintrospection=false -Dman=false -Dtests=false -Dbash_completion=false \
  -Dexamples=false -Dgtk_doc=false -Dpolkit=no \
  -Dsystemd_journal=false -Dsystemd_suspend_resume=false \
  -Dudevdir=/usr/lib/udev > /tmp/mm_setup.log 2>&1 || { tail -30 /tmp/mm_setup.log; exit 1; }
tail -6 /tmp/mm_setup.log
echo "=== ninja ==="
ninja -C /tmp/mm-build -j6 > /tmp/mm_ninja.log 2>&1 || { tail -40 /tmp/mm_ninja.log; exit 1; }
tail -6 /tmp/mm_ninja.log
echo "=== result ==="
ls -l /tmp/mm-build/src/ModemManager
echo "BUILD_OK"
