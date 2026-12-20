#!/bin/bash
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
$SSH 'bash -s' <<'EOF'
for s in ssh NetworkManager phosh iio-sensor-proxy hexagonrpcd-adsp-sensorspd modem-boot-fix wdt-feed; do
  printf "%-28s %s\n" "$s" "$(systemctl is-active $s)"
done
nmcli general status | head -2
aplay -l 2>&1 | head -2
EOF
echo CHK_SVC_DONE
