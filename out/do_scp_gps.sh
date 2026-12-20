#!/bin/bash
O=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
for f in qmi-loc-gan.py gpsfix qmi-loc-gan.service dev_gps_install.sh; do
  tr -d '\r' < "$O/$f" > "/tmp/$f"
done
scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null /tmp/qmi-loc-gan.py /tmp/gpsfix /tmp/qmi-loc-gan.service /tmp/dev_gps_install.sh root@192.168.0.56:/tmp/
ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56 'sh /tmp/dev_gps_install.sh'
