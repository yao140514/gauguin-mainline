#!/bin/bash
for i in $(seq 1 25); do
    r=$(ssh -o ConnectTimeout=4 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56 'uname -rv; echo ---OS; head -1 /etc/os-release; echo ---UP; cat /proc/uptime; echo ---BIN; which sshd amixer python3; echo ---SVC; systemctl is-active ssh wpa-wlan0 wdt-feed systemd-networkd 2>/dev/null' 2>/dev/null)
    if [ -n "$r" ]; then
        echo "SSH_OK"
        echo "$r"
        exit 0
    fi
    sleep 4
done
echo SSH_TIMEOUT
exit 1
