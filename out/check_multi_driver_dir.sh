#!/bin/bash
G=/home/yao14/gauguin/xbl.img_output/volume-525376/file-9e21fd93-9c72-4c15-8c4b-e77f1db2d792/section0/section1/volume-631008b0-b2d1-410a-8b49-2c5c4d8ecc7e
echo "=== file-cb29f4d1 (NpaDxe/RpmhDxe?) ==="
ls -la $G/file-cb29f4d1-*/ 
file $G/file-cb29f4d1-*/* 2>/dev/null
echo "=== ui strings ==="
for f in $G/file-cb29f4d1-*/*.ui; do echo "-- $f"; iconv -f UTF-16LE -t UTF-8 "$f" 2>/dev/null | head -2; strings "$f" | head -3; done
echo "=== check dirs with >1 ui ==="
for d in $G/file-*; do n=$(ls $d/*.ui 2>/dev/null | wc -l); if [ "$n" -gt 1 ]; then echo "$d: $n ui files"; fi; done | head -20
echo === "dirs with multiple pe ==="
for d in $G/file-*; do n=$(ls $d/*.pe 2>/dev/null | wc -l); if [ "$n" -gt 1 ]; then echo "$d: $n pe files"; fi; done | head -20
echo CHECK_MULTI_DONE
