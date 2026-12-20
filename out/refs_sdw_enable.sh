#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/stream.c
echo "=== stream.c 640-760 ==="
sed -n '640,760p' $K
echo "=== stream.c 250-380 ==="
sed -n '250,380p' $K
echo "=== stream.c 460-580 ==="
sed -n '460,580p' $K
echo REFS_SDW_ENABLE_DONE
