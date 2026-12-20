#!/bin/bash
mkdir -p /home/yao14/gauguin/tmp
echo "=== 读取 super 元数据（2MB） ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'dd if=/dev/sda33 bs=2M count=1 status=none' > /home/yao14/gauguin/tmp/super_meta.bin
ls -la /home/yao14/gauguin/tmp/super_meta.bin
echo "=== 解析 LP 元数据 ==="
python3 /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/lp_dump.py /home/yao14/gauguin/tmp/super_meta.bin
echo LP_DUMP_RUN_DONE
