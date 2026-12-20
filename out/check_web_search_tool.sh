#!/bin/bash
export http_proxy=http://127.0.0.1:7897
export https_proxy=http://127.0.0.1:7897
echo "=== test proxy ==="
curl -s -m 10 -o /dev/null -w "xiaomifirmwareupdater: %{http_code}\n" https://xiaomifirmwareupdater.com/firmware/gauguin/ || echo fail
echo "=== check github search API for edk2 gauguin/sm7225 ==="
curl -s -m 15 "https://api.github.com/search/repositories?q=edk2+gauguin+OR+sm7225+OR+lagoon+OR+sm6350&per_page=10" | head -c 3000
echo
