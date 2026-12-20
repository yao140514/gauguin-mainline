#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/stream.c
echo "=== stream.c 540-640 ==="
sed -n '540,640p' $K
echo "=== sdw_enable_disable_ports ==="
awk '/static int sdw_enable_disable_ports/{f=1} f{print NR": "$0} f&&/^}/{exit}' $K | head -70
echo "=== sdw_enable_stream ==="
awk '/int sdw_enable_stream/{f=1} f{print NR": "$0} f&&/^}/{exit}' $K | head -70
echo REFS_ENABLE2_DONE
