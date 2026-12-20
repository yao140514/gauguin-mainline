#!/bin/bash
echo "=== 在本地源码树中搜索 adux1050 / pollux / castor 的 DTS ==="
for d in /home/yao14/gauguin/src /home/yao14/gauguin/kernel /home/yao14/gauguin/los24 /home/yao14/gauguin/lineage24 /home/yao14/gauguin/mainline /home/yao14/gauguin/linux-7.3.7; do
  [ -d "$d" ] || continue
  echo "--- $d ---"
  grep -rlE "adux1050|adux1x50|adux1050_pollux|adux1050_castor" "$d" --include="*.dts" --include="*.dtsi" 2>/dev/null | head -5
done
echo "=== 在 Android 源码各处搜 adux1050（排除大二进制） ==="
grep -rn "adux1050" /home/yao14/gauguin/src/arch 2>/dev/null | head -10
ls /home/yao14/gauguin/src/arch/arm64/boot/dts/qcom 2>/dev/null | head -10
echo ===
grep -rn "adux" /home/yao14/gauguin/src/drivers 2>/dev/null | head -10
echo GREP_ADUX_DONE
