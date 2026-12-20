#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
for r in /sys/class/remoteproc/remoteproc*; do echo "$r name=$(cat $r/name 2>/dev/null) state=$(cat $r/state 2>/dev/null)"; done
echo "=== 服务 ==="
systemctl is-active hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd iio-sensor-proxy
echo RP_PROC_DONE
'
echo RC=$?
