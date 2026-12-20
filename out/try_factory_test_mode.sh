#!/bin/sh
# 测试 DMS 模式切换是否任何转换都可用
echo "=== try factory-test ==="
timeout 8 qmicli -p -d qrtr://0 --dms-set-operating-mode=factory-test 2>&1 | head -3
timeout 8 qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -3
echo "=== back to online ==="
timeout 8 qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1 | head -3
timeout 8 qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -3
