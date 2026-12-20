#!/bin/bash
# 设备已跑 apps35：等 SSH 后立刻 SIGSTOP pipewire/wireplumber，看能否活过 43s
wait_ssh() {
	for i in $(seq 1 60); do
		if ssh -o BatchMode=yes -o ConnectTimeout=4 root@192.168.0.56 true 2>/dev/null; then
			return 0
		fi
		sleep 2
	done
	return 1
}
wait_ssh || { echo NO_SSH; exit 1; }
echo "ssh up, uptime:"
ssh -o BatchMode=yes root@192.168.0.56 'uptime'
ssh -o BatchMode=yes root@192.168.0.56 'pkill -STOP -f wireplumber; pkill -STOP -f pipewire; echo stopped: ; ps aux | grep -E "[w]ireplumber|[p]ipewire" | head -5; uptime'
sleep 40
echo "--- after 40s ---"
ssh -o BatchMode=yes -o ConnectTimeout=6 root@192.168.0.56 'uptime; dmesg | tail -2; journalctl --list-boots 2>/dev/null | tail -2' 2>&1 || echo SSH_LOST_MAYBE_REBOOTED
sleep 8
ssh -o BatchMode=yes -o ConnectTimeout=6 root@192.168.0.56 'uptime' 2>&1
