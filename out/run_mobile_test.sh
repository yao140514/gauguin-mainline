#!/bin/bash
# 上传并运行移动数据接口连通性测试
cd /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
sed -i 's/\r$//' test_mobile.py
scp -o ConnectTimeout=8 test_mobile.py root@192.168.0.56:/root/test_mobile.py
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
python3 /root/test_mobile.py
echo "--- qmapmux0.0 地址 ---"
ip -br addr show qmapmux0.0
echo "--- mmcli -m 0 关键行 ---"
mmcli -m 0 2>&1 | grep -E "state|power|operator|registr|signal|access" | head -12
echo MOBILE_TEST_DONE2
'
