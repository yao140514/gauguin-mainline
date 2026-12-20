#!/bin/bash
# 打开 qcom_pd_mapper 动态调试，等 55 秒观察 ADSP sensor PD 的查询与应答
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
mount | grep -q debugfs || mount -t debugfs none /sys/kernel/debug 2>/dev/null
echo "file qcom_pd_mapper.c +p" > /sys/kernel/debug/dynamic_debug/control 2>&1 || echo "dynamic_debug 写失败"
dmesg -c > /dev/null 2>&1
echo "已清 dmesg，等待 55 秒..."
sleep 55
echo "=== dmesg 中 PDM/sensor/user-pd 相关 ==="
dmesg | grep -iE "PDM|sensor_process|USER-PD|qcom_pd_mapper|domain|fatal error|crash" | head -40
echo "=== dmesg 行数 ==="
dmesg | wc -l
echo PD_DEBUG_DONE
' 2>&1
echo "SCRIPT_RC=$?"
