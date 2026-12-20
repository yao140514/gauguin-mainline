#!/bin/bash
cd /home/yao14/gauguin/edk2-msm/Silicon/Qualcomm
for s in sm6225 sm6375 sm7125 sm7150 sm7325 sm8150 sm8250; do
  echo "--- $s ---"
  grep -c "1d84000\|UFS\|0x01D84000\|0x1D84000" $s/Library/PlatformMemoryMapLib/PlatformMemoryMapLib.c 2>/dev/null | head -1
  grep -iE "ufs|0x01d8|0x1d8" $s/Library/PlatformMemoryMapLib/PlatformMemoryMapLib.c 2>/dev/null | head -3
done
echo "=== FD_BASE each soc ==="
cd /home/yao14/gauguin/edk2-msm
for f in configs/sm*.conf; do echo "$f: $(tr '\n' ' ' < $f)"; done
echo SOC_SIMILARITY_DONE
