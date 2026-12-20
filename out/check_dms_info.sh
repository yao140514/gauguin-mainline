#!/bin/sh
# 查看 DMS 基础信息（判断 NV/EFS 是否正常）
echo "=== manufacturer ==="
timeout 8 qmicli -p -d qrtr://0 --dms-get-manufacturer 2>&1 | head -4
echo "=== model ==="
timeout 8 qmicli -p -d qrtr://0 --dms-get-model 2>&1 | head -4
echo "=== revision ==="
timeout 8 qmicli -p -d qrtr://0 --dms-get-revision 2>&1 | head -6
echo "=== hw revision ==="
timeout 8 qmicli -p -d qrtr://0 --dms-get-hardware-revision 2>&1 | head -4
echo "=== modem firmware list ==="
ls -la /lib/firmware/qcom/ | grep -i modem
