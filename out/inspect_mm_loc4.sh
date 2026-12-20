#!/bin/bash
set -u
cd /home/yao14/gauguin/tmp
if [ ! -f mm-src/src/mm-shared-qmi.c ]; then
  curl -sS -m 120 -o modemmanager_1.23.4.orig.tar.gz http://ports.ubuntu.com/ubuntu-ports/pool/main/m/modemmanager/modemmanager_1.23.4.orig.tar.gz
  rm -rf mm-src && mkdir mm-src && tar -xf modemmanager_1.23.4.orig.tar.gz -C mm-src --strip-components=1
fi
F=mm-src/src/mm-shared-qmi.c
echo "===== setup_required_nmea_traces start / timeout ====="
grep -n "setup_required_nmea_traces\|loc_get_nmea_types_ready\|Operation timed out" $F | head -20
sed -n '5260,5300p' $F
echo "===== 5330-5410 ====="
sed -n '5330,5420p' $F
echo "===== 5150-5260 (caller + timeout) ====="
sed -n '5180,5260p' $F
