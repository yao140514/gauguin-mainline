#!/bin/bash
set -u
cd /home/yao14/gauguin/tmp/mm-src/src
echo "===== 6690-6760 (LOC capabilities?) ====="
sed -n '6690,6760p' mm-shared-qmi.c
echo "===== 7100-7175 (peek_client) ====="
sed -n '7100,7175p' mm-shared-qmi.c
echo "===== 6480-6560 (load capabilities) ====="
sed -n '6480,6560p' mm-shared-qmi.c
