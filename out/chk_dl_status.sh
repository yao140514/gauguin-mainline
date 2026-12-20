#!/bin/bash
echo "=== now ==="; date
echo "=== curl process ==="
ps -eo pid,etime,args | grep "[c]url" | head
echo "=== file ==="
ls -la /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/backup/
echo "=== tcp connections to 8899 ==="
ss -tnp 2>/dev/null | grep 8899 | head
echo CHK_DL_STATUS_DONE
