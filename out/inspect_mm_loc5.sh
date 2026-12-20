#!/bin/bash
set -u
cd /home/yao14/gauguin/tmp
F=mm-src/src/mm-shared-qmi.c
echo "===== 6400-6480 (enable location gathering main flow) ====="
sed -n '6400,6480p' $F
echo "===== 5420-5520 (setup_required_nmea_traces rest) ====="
sed -n '5400,5520p' $F
