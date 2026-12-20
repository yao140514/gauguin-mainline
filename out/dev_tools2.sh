#!/bin/sh
for t in gcc meson ninja pkg-config; do printf "%s: " $t; command -v $t 2>/dev/null || echo MISSING; done
meson --version 2>/dev/null
ninja --version 2>/dev/null
for p in qmi-glib mbim-glib qrtr-glib libsystemd; do printf "%s: " $p; pkg-config --modversion $p 2>/dev/null || echo MISSING; done
