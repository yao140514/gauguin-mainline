#!/bin/bash
# 检查可用 MM 版本 & 下载 libqmi 源码
set -u
echo "=== MM versions in ports index ==="
grep -oE 'modemmanager_[0-9][^"]+orig\.tar\.[a-z]+' /tmp/mm_index.html | sort -u | head -20
grep -oE 'modemmanager_1\.2[0-9]\.[0-9]+' /tmp/mm_index.html | sort -u | head
echo "=== libqmi index ==="
U=http://ports.ubuntu.com/ubuntu-ports/pool/main/libq/libqmi/
curl -sS -m 30 "$U" -o /tmp/libqmi_index.html
grep -oE 'libqmi_[0-9][^"]+orig\.tar\.[a-z]+' /tmp/libqmi_index.html | sort -u | head -10
echo "=== download libqmi 1.35.2 ==="
for f in $(grep -oE 'libqmi_1\.35\.2[^"]+orig\.tar\.[a-z]+' /tmp/libqmi_index.html | sort -u); do
  curl -sS -m 90 -o /tmp/$f "$U$f" && echo "got $f $(stat -c%s /tmp/$f)"
done
ls -l /tmp/libqmi*.tar.* 2>/dev/null
