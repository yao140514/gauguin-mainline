#!/bin/sh
echo "=== sources ==="
head -20 /etc/apt/sources.list.d/ubuntu.sources 2>/dev/null
echo "=== update ==="
timeout 90 apt-get update -qq 2>&1 | tail -5
echo "=== policy neard ==="
apt-cache policy neard 2>&1 | head -6
echo "=== policy i2c-tools ==="
apt-cache policy i2c-tools 2>&1 | head -6
echo DONE
