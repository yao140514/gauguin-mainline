#!/bin/bash
S="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
$S 'cat /proc/uptime; echo ---SVC; systemctl is-active hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd wdt-feed wpa-wlan0; echo ---CRASH; dmesg | grep -c "sensor_process.*crash"; echo ---EXT4; dmesg | grep -iE "EXT4-fs" | tail -3; echo ---DM; dmesg | grep -iE "hexagon|fastrpc|sensor_process|recovering adsp" | tail -8' 2>&1
