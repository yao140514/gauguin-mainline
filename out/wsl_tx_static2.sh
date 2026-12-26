#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== files with ports-sinterval-low ==="
grep -rln "ports-sinterval-low" $K/arch/arm64/boot/dts/qcom/ | head -15
echo "=== files with 3230000 (swr2) ==="
grep -rln "3230000" $K/arch/arm64/boot/dts/qcom/ | head -15
echo "=== sm8250 swr2 block example ==="
for f in $(grep -rln "3230000" $K/arch/arm64/boot/dts/qcom/*.dts* | head -3); do
  echo "--- $f"
  grep -n -A28 "soundwire@3230000" "$f" | head -40
done
echo "=== done ==="
