#!/bin/bash
cd /home/yao14/gauguin/tmp/mm-src/src
sed -n '5215,5465p' mm-shared-qmi.c > /tmp/mm_nmea_code.txt
wc -l /tmp/mm_nmea_code.txt
cat /tmp/mm_nmea_code.txt
