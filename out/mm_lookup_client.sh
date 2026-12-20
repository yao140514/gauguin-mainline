#!/bin/bash
cd /home/yao14/gauguin/tmp/mm-src/src
L=$(grep -n '^lookup_client' mm-port-qmi.c | head -1 | cut -d: -f1)
echo "lookup_client at $L"
sed -n "$((L-5)),$((L+40))p" mm-port-qmi.c
