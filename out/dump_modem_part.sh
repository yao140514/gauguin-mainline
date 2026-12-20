#!/bin/bash
# dump 设备 modem 分区到 WSL 并于本地分析
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'blockdev --getsize64 /dev/sde48'
time ssh -T -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'dd if=/dev/sde48 bs=4M status=none' > /home/yao14/gauguin/modem_part.img
ls -la /home/yao14/gauguin/modem_part.img
file /home/yao14/gauguin/modem_part.img
echo "=== 根目录 hexdump 前 512 字节 ==="
xxd /home/yao14/gauguin/modem_part.img | head -20
echo DUMP_DONE
