#!/bin/bash
set -u
cd /tmp
if [ ! -d libqmi-src ]; then
  rm -rf libqmi-src && mkdir libqmi-src && tar -xf libqmi_1.35.2.orig.tar.gz -C libqmi-src --strip-components=1
fi
F=$(find libqmi-src -name 'qmicli.c' -o -name 'qmicli-loc.c' | head -3)
echo "FILES: $F"
echo "=== loc-start / get-nmea-types / set-nmea-types in qmicli ==="
grep -rn "loc_start\|loc_get_nmea_types\|loc_set_nmea_types\|set_fix_recurrence\|set_intermediate\|set_minimum_interval" libqmi-src/src/qmicli/*.c | head -40
echo "=== re-fetch MM index ==="
curl -sS -m 30 http://ports.ubuntu.com/ubuntu-ports/pool/main/m/modemmanager/ -o /tmp/mm_index.html
grep -oE 'modemmanager_[0-9][^"]+orig\.tar\.[a-z]+' /tmp/mm_index.html | sort -u | head
