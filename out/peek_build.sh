#!/bin/bash
S=/home/yao14/gauguin/scripts/build-gauguin.sh
echo "=== lines: $(wc -l < $S) ==="
sed -n '1,55p' $S
echo "=== toolchain/defconfig/bootimg refs ==="
grep -n 'CROSS_COMPILE\|clang\|LLVM\|defconfig\|make .*Image\|mkbootimg\|GKI\|ramdisk\|BOOT_IMG\|OUT_IMG' $S | head -30
echo "=== done ==="
