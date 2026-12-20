#!/bin/bash
# 探测设备 USB 网络上的端口与 SSH banner
H=192.168.137.2
for p in 22 23 2323 5555; do
	if timeout 3 bash -c "exec 3<>/dev/tcp/$H/$p" 2>/dev/null; then
		echo "$p open"
	else
		echo "$p closed"
	fi
done
echo "--- banner ---"
timeout 6 bash -c "exec 3<>/dev/tcp/$H/22; head -c 80 <&3" 2>&1 | cat -v
echo
