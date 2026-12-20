#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
export DEBIAN_FRONTEND=noninteractive
echo "=== nproc/mem ==="
nproc; free -h | head -2
echo "=== apt update ==="
apt-get update -qq 2>&1 | tail -3
echo "=== apt install ==="
apt-get install -y -qq --no-install-recommends \
  meson ninja-build pkg-config \
  libglib2.0-dev libglib2.0-bin \
  libqmi-glib-dev \
  libprotobuf-c-dev protobuf-c-compiler \
  libgudev-1.0-dev libpolkit-gobject-1-dev libudev-dev \
  gobject-introspection libgirepository1.0-dev \
  linux-libc-dev build-essential 2>&1 | tail -5
echo "=== 版本 ==="
meson --version; ninja --version
pkg-config --modversion glib-2.0 libqmi-glib protobuf-c gudev-1.0 polkit-gobject-1 gobject-introspection-1.0 2>&1
ls /usr/include/misc/fastrpc.h 2>&1 || echo "no misc/fastrpc.h"
'
echo RC=$?
