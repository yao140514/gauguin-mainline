#!/bin/bash
S="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
$S 'cat /proc/uptime; echo ---CRASH; dmesg | grep -c "sensor_process.*crash"; echo ---ROOTHASH; getent shadow root | cut -d: -f2 | cut -c1-3; echo ---SSC; ssccli --sensor accelerometer 2>&1 | head -3; echo ---SESS; loginctl list-sessions --no-legend 2>&1 | head -4; echo ---PHOSH; systemctl is-active phosh; echo ---NMCON; nmcli -t -f NAME,DEVICE connection show --active 2>&1 | head -3' 2>&1 | tail -20
