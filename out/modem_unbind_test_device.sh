#!/bin/sh
# 设备端：unbind/bind modem 驱动重启 modem，再重做 UIM 会话并试 online
echo "===== modem unbind/bind test $(date) ====="
echo "before: $(cat /sys/class/remoteproc/remoteproc1/state 2>&1)"
echo "qrtr before: $(qrtr-lookup 2>/dev/null | wc -l)"

echo "4080000.remoteproc" > /sys/bus/platform/drivers/qcom_q6v5_pas/unbind 2>&1
echo "unbind rc=$?"
sleep 3
echo "after unbind: $(ls /sys/class/remoteproc/ 2>&1 | tr "\n" " ")"

echo "4080000.remoteproc" > /sys/bus/platform/drivers/qcom_q6v5_pas/bind 2>&1
echo "bind rc=$?"
i=0
while [ $i -lt 30 ]; do
  s=$(cat /sys/class/remoteproc/remoteproc1/state 2>/dev/null)
  [ "$s" = "running" ] && break
  sleep 1
  i=$((i+1))
done
echo "after bind: state=$s waited=${i}s"
dmesg | tail -8

sleep 10
echo "qrtr after: $(qrtr-lookup 2>/dev/null | wc -l)"
echo "--- dms-get-operating-mode ---"
qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1
echo "--- gauguin-modem-uim.sh ---"
sh /usr/local/sbin/gauguin-modem-uim.sh 2>&1
echo "--- dms-set-operating-mode=online ---"
qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1
echo "--- dms-get-operating-mode after ---"
qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1
ip -br link 2>/dev/null | grep -E "rmnet|wlan0"
echo "===== done $(date) ====="
