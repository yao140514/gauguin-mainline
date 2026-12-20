#!/bin/bash
SSH="ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
for i in $(seq 1 45); do
  sleep 3
  OUT=$($SSH 'echo BACK_OK; uname -a; uptime' 2>/dev/null) && { echo "$OUT"; break; }
  echo "wait $i"
done
$SSH 'echo "=== services ==="; for s in ssh NetworkManager phosh iio-sensor-proxy hexagonrpcd-adsp-sensorspd modem-boot-fix; do printf "%-28s %s\n" "$s" "$(systemctl is-active $s 2>&1)"; done; echo "=== snd ==="; ls /dev/snd 2>&1 | tr "\n" " "; echo; aplay -l 2>&1 | head -3; echo "=== nm ==="; nmcli general status 2>&1 | head -3' 2>&1
echo WAIT_MAINLINE_DONE
