#!/bin/sh
# 设备端：重启 modem remoteproc（此时 rmtfs/tqftpserv 已就绪），重新做 UIM 会话，再试 online
echo "===== modem restart test $(date) ====="
echo "before state: $(cat /sys/class/remoteproc/remoteproc1/state)"
echo "before qrtr count: $(qrtr-lookup 2>/dev/null | wc -l)"

echo stop > /sys/class/remoteproc/remoteproc1/state
sleep 3
echo "after stop state: $(cat /sys/class/remoteproc/remoteproc1/state)"

echo start > /sys/class/remoteproc/remoteproc1/state
i=0
while [ $i -lt 30 ]; do
  [ "$(cat /sys/class/remoteproc/remoteproc1/state 2>/dev/null)" = "running" ] && break
  sleep 1
  i=$((i+1))
done
echo "after start state: $(cat /sys/class/remoteproc/remoteproc1/state) (waited ${i}s)"

sleep 10
echo "qrtr count after restart: $(qrtr-lookup 2>/dev/null | wc -l)"
echo "--- dms-get-operating-mode (before uim) ---"
qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1

echo "--- 运行 gauguin-modem-uim.sh ---"
sh /usr/local/sbin/gauguin-modem-uim.sh 2>&1

echo "--- dms-set-operating-mode=online ---"
qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1
echo "--- dms-get-operating-mode after ---"
qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1
echo "--- ip link ---"
ip -br link 2>/dev/null | grep -E "rmnet|wlan0|usb0"
echo "===== done $(date) ====="
