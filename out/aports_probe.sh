#!/bin/bash
echo "=== Alpine aports hexagonrpcd APKBUILD ==="
curl -sSL --connect-timeout 8 --max-time 30 "https://gitlab.alpinelinux.org/alpine/aports/-/raw/master/community/hexagonrpcd/APKBUILD" 2>&1 | head -60
echo "=== Alpine aports iio-sensor-proxy APKBUILD ==="
curl -sSL --connect-timeout 8 --max-time 30 "https://gitlab.alpinelinux.org/alpine/aports/-/raw/master/community/iio-sensor-proxy/APKBUILD" 2>&1 | head -80
echo "=== pmaports search hexagonrpcd ==="
curl -sS --connect-timeout 8 --max-time 30 "https://gitlab.com/api/v4/projects/postmarketOS%2Fpmaports/search?scope=blobs&search=hexagonrpcd" 2>&1 | tr ',' '\n' | grep -E '"path"|"filename"' | head -20
echo APORTS_PROBE_DONE
