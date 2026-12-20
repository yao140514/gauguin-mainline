#!/bin/bash
# 回滚后确认稳定：等 90 秒后检查 uptime 与启动次数
sleep 60
for i in $(seq 1 20); do
	if ssh -o BatchMode=yes -o ConnectTimeout=5 root@192.168.0.56 true 2>/dev/null; then break; fi
	sleep 5
done
sleep 45
ssh -o BatchMode=yes root@192.168.0.56 'uptime; journalctl --list-boots 2>/dev/null | tail -2; cat /proc/asound/cards | head -2; ip -br link show wlan0 | head -1'
