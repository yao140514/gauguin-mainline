#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== .config FASTrPC / SLPI / SSC ==="
grep -iE "fastrpc|slpi|ssc|sensor" .config | head -20
echo "=== 内核源码是否有 fastrpc 驱动 ==="
ls drivers/misc/fastrpc.c drivers/misc/qcom-fastrpc* 2>/dev/null || echo "no fastrpc source"
ls drivers/soc/qcom/ | grep -iE "fastrpc|slpi" | head
echo "=== 设备：fastrpc / 相关设备节点 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
ls /dev/fastrpc* /dev/adsprpc* 2>/dev/null || echo "no fastrpc dev"
dmesg | grep -iE "fastrpc|slpi|sensor_process|ssc" | head -15
echo "qrtr node5 services:"; qrtr-lookup 2>/dev/null | awk "\$4==5" | head -20
echo FASTRPC_DEV_DONE
' 2>&1
echo FASTPRC_CHECK_DONE
