#!/bin/bash
S="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
out=$($S 'cat /proc/uptime; echo ---SVC; systemctl is-active wdt-feed ssh wpa-wlan0; echo ---DM; dmesg | tail -12' 2>&1)
echo "$out"
