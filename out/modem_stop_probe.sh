#!/bin/bash
# 探测 remoteproc stop 为何无效 + sysfs 结构
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== driver sysfs ==="
ls /sys/bus/platform/drivers/qcom_q6v5_pas/ 2>&1
echo "=== 当前 state ==="
cat /sys/class/remoteproc/remoteproc1/state
echo "=== 写 stop（看返回）==="
echo stop > /sys/class/remoteproc/remoteproc1/state 2>&1; echo "rc=$?"
sleep 3
echo "state now: $(cat /sys/class/remoteproc/remoteproc1/state)"
dmesg | tail -6
echo STOP_PROBE_DONE
' 2>&1
echo "SCRIPT_RC=$?"
