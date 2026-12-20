#!/bin/bash
cd /home/yao14/gauguin/tmp/mm-src
echo "=== meson_options.txt ==="
cat meson_options.txt
echo "=== required deps in meson.build ==="
grep -nE "dependency\(|find_program\(|meson_version" meson.build | head -40
