#!/bin/bash
set -e
cd /tmp
rm -rf mm-src && mkdir mm-src && tar -xf modemmanager_1.23.4.orig.tar.gz -C mm-src --strip-components=1
F=mm-src/src/mm-broadband-modem-qmi.c
echo "=== lines with NMEA / start GPS engine ==="
grep -n "setup required NMEA\|start GPS engine\|set_nmea_types\|loc_start\|register_events\|set_operation_mode\|set_engine_lock\|inject" $F | head -40
echo "=== context around NMEA ==="
grep -n "setup required NMEA" $F | head -2
