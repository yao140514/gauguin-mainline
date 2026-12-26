#!/bin/bash
cd /home/yao14/gauguin/tmp || exit 1
echo "=== fetch mozilla Packages index ==="
curl -fsSL --max-time 120 -o Packages.gz https://packages.mozilla.org/apt/dists/mozilla/main/binary-arm64/Packages.gz && ls -la Packages.gz || echo "CURL_INDEX_FAIL"
if [ -s Packages.gz ]; then
  zcat Packages.gz | awk '/^Package: firefox$/{f=1} f{print} /^$/{if(f) exit}' | head -30
fi
