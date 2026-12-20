#!/bin/sh
# 重启 modem  remoteproc，再激活 UIM 会话并试 online
echo "=== stop modem ==="
echo stop > /sys/class/remoteproc/remoteproc1/state 2>&1
sleep 2
cat /sys/class/remoteproc/remoteproc1/state
echo "=== start modem ==="
echo start > /sys/class/remoteproc/remoteproc1/state 2>&1
# 等 DMS 可用
i=0
while [ $i -lt 30 ]; do
	if timeout 3 qmicli -p -d qrtr://0 --dms-get-operating-mode >/dev/null 2>&1; then
		echo "dms ready after ${i}s"; break
	fi
	i=$((i+1)); sleep 1
done
sleep 2
echo "=== uim select ==="
sh /root/uim_select.sh
