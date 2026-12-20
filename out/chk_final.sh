#!/bin/bash
S="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
ok=0
for i in $(seq 1 30); do
  r=$($S 'echo SSH_OK' 2>/dev/null)
  if [ "$r" = "SSH_OK" ]; then ok=1; break; fi
  sleep 4
done
echo "SSH_UP ok=$ok try=$i"
if [ $ok -eq 1 ]; then
  $S 'echo ===OS; head -1 /etc/os-release; echo ===UP; cat /proc/uptime; echo ===SVC; for s in phosh ssh NetworkManager systemd-networkd hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd wdt-feed seatd bluetooth; do echo -n "$s="; systemctl is-active $s 2>/dev/null; done; echo ===NET; ip -br addr show wlan0 2>&1; echo ===CRASH; dmesg | grep -c "sensor_process.*crash"; echo ===USER; id gauguin; echo ===IIO; systemctl is-active iio-sensor-proxy 2>&1; echo ===DMTAIL; dmesg | tail -3' 2>&1 | tail -40
else
  echo SSH_FAIL
fi
