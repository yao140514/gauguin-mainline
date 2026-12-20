#!/bin/bash
cd /home/yao14/gauguin/dl
curl -fsSL --connect-timeout 10 --max-time 150 -o hexagonrpc-pr31.tar.gz \
  "https://codeload.github.com/xiaquwan1001/hexagonrpc/tar.gz/a23886a1e4b5b62de30b20cf78740af99e360c67" \
  && echo DL_PR31_OK || echo DL_PR31_FAIL
ls -la hexagonrpc-pr31.tar.gz
rm -rf hexagonrpc-pr31
mkdir hexagonrpc-pr31
tar xzf hexagonrpc-pr31.tar.gz -C hexagonrpc-pr31 --strip-components=1
cd hexagonrpc-pr31
echo "=== 文件 ==="
find . -maxdepth 2 -type f | sort | head -50
echo "=== hexagonrpcd.1 用法 ==="
grep -n -A3 "usage\|-O\|overlay\|OPTIONS" hexagonrpcd/hexagonrpcd.1 | head -40
echo "=== main options ==="
cat meson.options 2>/dev/null
echo "=== rpcd.c 选项解析 ==="
grep -n "getopt\|case '\|O_DIR\|overlay" hexagonrpcd/rpcd.c | head -30
echo "=== README 里 overlay 说明 ==="
grep -n -i -B2 -A8 "overlay" README.md hexagonrpcd/hexagonrpcd.1 2>/dev/null | head -80
echo PR31_INSPECT_DONE
