#!/bin/bash
set -u
cd /home/yao14/gauguin/tmp
if [ ! -f modemmanager_1.24.2.orig.tar.xz ]; then
  curl -sS -m 120 -o modemmanager_1.24.2.orig.tar.xz http://ports.ubuntu.com/ubuntu-ports/pool/main/m/modemmanager/modemmanager_1.24.2.orig.tar.xz
fi
ls -l modemmanager_1.24.2.orig.tar.xz
rm -rf mm124 && mkdir mm124 && tar -xf modemmanager_1.24.2.orig.tar.xz -C mm124 --strip-components=1
F=mm124/src/mm-shared-qmi.c
echo "=== 124: setup_required_nmea_traces & loc_get_nmea_types_ready ==="
grep -n "setup_required_nmea_traces\|loc_get_nmea_types_ready\|get-nmea-types\|set-nmea-types" $F | head -30
echo "=== context of loc_get_nmea_types_ready ==="
L=$(grep -n "loc_get_nmea_types_ready (" $F | head -1 | cut -d: -f1)
[ -n "$L" ] && sed -n "${L},$((L+60))p" $F
