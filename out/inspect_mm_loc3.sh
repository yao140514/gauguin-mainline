#!/bin/bash
cd /tmp/mm-src/src
echo "===== 5300-5390 (nmea set) ====="
sed -n '5300,5390p' mm-shared-qmi.c
echo "===== 5620,5730 (loc start) ====="
sed -n '5620,5730p' mm-shared-qmi.c
echo "===== 6280-6420 (sequence) ====="
sed -n '6280,6420p' mm-shared-qmi.c
