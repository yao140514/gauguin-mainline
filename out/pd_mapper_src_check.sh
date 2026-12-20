#!/bin/bash
cd /home/yao14/gauguin/pd-mapper
echo "=== pd-mapper.c 里 json/路径相关 ==="
grep -nE "json|firmware|path|vendor|etc" pd-mapper.c | head -40
echo "=== json.c 关键函数 ==="
grep -nE "glob|path|open|fopen|dir" json.c | head -20
echo "=== Makefile ==="
cat Makefile
echo "=== service ==="
cat pd-mapper.service.in
echo SRC_DONE
