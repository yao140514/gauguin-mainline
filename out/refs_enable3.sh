#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/stream.c
echo "=== stream.c 280-395 ==="
sed -n '280,395p' $K
echo "=== _sdw_enable_stream ==="
awk '/static int _sdw_enable_stream/{f=1} f{print NR": "$0} f&&/^}/{exit}' $K | head -50
echo "=== sdw_prepare_stream (core) part ==="
awk '/int sdw_prepare_stream/{f=1} f{print NR": "$0} f&&/^}/{exit}' $K | head -60
echo REFS_ENABLE3_DONE
