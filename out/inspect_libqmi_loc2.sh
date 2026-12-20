#!/bin/bash
set -u
mkdir -p /home/yao14/gauguin/tmp/qmi-src
cd /home/yao14/gauguin/tmp
if [ ! -f libqmi_1.35.2.orig.tar.gz ]; then
  curl -sS -m 120 -o libqmi_1.35.2.orig.tar.gz http://ports.ubuntu.com/ubuntu-ports/pool/main/libq/libqmi/libqmi_1.35.2.orig.tar.gz
fi
if [ ! -f qmi-src/src/qmicli/qmicli-loc.c ]; then
  tar -xf libqmi_1.35.2.orig.tar.gz -C qmi-src --strip-components=1
fi
cd qmi-src/src/qmicli
echo "===== 880-1060 (get/set nmea types) ====="
sed -n '880,1060p' qmicli-loc.c
