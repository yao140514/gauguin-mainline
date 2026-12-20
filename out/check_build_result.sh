#!/bin/bash
LOG=/home/yao14/gauguin/out/build-fastrpc.log
echo "=== 日志开头 ==="
head -c 400 "$LOG" | tr -d '\r'
echo
echo "=== 关键行 ==="
sed 's/\x1b\[[0-9;]*m//g' "$LOG" | grep -nE "^==>|!!|FASTRPC|fastrpc|Error|error:|built|boot.img|失败|未内建" | head -40
echo "=== 修改时间 ==="
date
ls -la /home/yao14/gauguin/out/boot.img
echo "=== 内核 .config FASTRPC ==="
grep -iE "QCOM_FASTRPC|QCOM_Q6V5_PAS|QCOM_QRTR" /home/yao14/gauguin/linux-7.3.7/.config
echo BUILD_CHECK_DONE
