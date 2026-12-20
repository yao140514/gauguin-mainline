#!/bin/bash
# 在 WSL 直连下载 ModemManager 1.23.4 源码 orig tarball
set -u
U=http://ports.ubuntu.com/ubuntu-ports/pool/main/m/modemmanager/
curl -sS -m 30 "$U" -o /tmp/mm_index.html
echo "=== matching files ==="
grep -oE 'href="[^"]+"' /tmp/mm_index.html | grep -E '1\.23\.4' | head -20
echo "=== try download orig ==="
for f in modemmanager_1.23.4.orig.tar.xz modemmanager_1.23.4.orig.tar.gz; do
  code=$(curl -sS -m 60 -o /tmp/$f -w '%{http_code}' "$U$f")
  echo "$f -> $code size=$(stat -c%s /tmp/$f 2>/dev/null)"
  if [ "$code" = "200" ]; then tar -tf /tmp/$f | head -3; break; fi
done
