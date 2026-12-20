#!/bin/sh
# 把 WiFi 连接改为静态 IP 192.168.0.56/24（网关 192.168.0.1）
# 由 WSL 通过 ssh 执行；修改前备份连接文件
set -e
CON="ChinaNet-Yao"
SRC="/etc/NetworkManager/system-connections/${CON}.nmconnection"
BAK="/root/${CON}.nmconnection.bak-staticip-$(date +%s)"

if [ -f "$SRC" ] && [ ! -f "$BAK" ]; then
	cp -a "$SRC" "$BAK"
	echo "backup: $BAK"
fi

nmcli con mod "$CON" \
	ipv4.method manual \
	ipv4.addresses 192.168.0.56/24 \
	ipv4.gateway 192.168.0.1 \
	ipv4.dns "192.168.0.1,223.5.5.5"
echo "nmcli mod done"

# 后台应用，避免 SSH 会话被断开时中断
nohup sh -c 'sleep 1; nmcli con down "ChinaNet-Yao" || true; nmcli con up "ChinaNet-Yao"' \
	>/tmp/ipchange.log 2>&1 &
echo "reapply started"
