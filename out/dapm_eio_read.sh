#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/soc-dapm.c
for l in 397 1002 1011 1697 1718; do
  echo "=== soc-dapm.c 行 $l 附近 ==="
  sed -n "$((l-14)),$((l+8))p" $F
done
echo DAPM_EIO_READ_DONE
