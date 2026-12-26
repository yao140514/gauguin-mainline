#!/bin/bash
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.56"
$SSH 'bash -s' <<'EOF'
echo "uptime_s=$(cut -d' ' -f1 /proc/uptime)"
dmesg | tail -6
echo "=== who has watchdog open ==="
for p in /proc/[0-9]*; do
  for fd in $p/fd/*; do
    t=$(readlink "$fd" 2>/dev/null)
    if [ "$t" = "/dev/watchdog" ] || [ "$t" = "/dev/watchdog0" ]; then
      echo "PID ${p#/proc/}: $t"
    fi
  done
done 2>/dev/null
echo "=== apt sources ==="
grep -rh '^deb ' /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null | head -6
ls /var/lib/apt/lists 2>/dev/null | head -5
EOF
