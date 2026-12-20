#!/bin/bash
set -u
cd /home/yao14/gauguin/tmp/mm-src/src
echo "=== proxy flag usage ==="
grep -rn "QMI_DEVICE_OPEN_FLAGS_PROXY\|no-proxy\|NO_PROXY\|use_qmi_proxy\|QMI_PROXY" . | head -20
echo "=== MM main options ==="
grep -n "no-proxy\|proxy" main.c | head -20
echo "=== qmi_device_open context in mm-port-qmi.c ==="
grep -n "open_flags" mm-port-qmi.c | head -20
sed -n '2530,2630p' mm-port-qmi.c
