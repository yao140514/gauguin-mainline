#!/bin/bash
H=192.168.0.47
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@$H"
$SSH 'echo === netplan-dir; ls -la /etc/netplan/; echo === netplan-yaml; for f in /etc/netplan/*.yaml; do echo "--- $f"; cat "$f"; done; echo === prev-boot-tail; journalctl -b -1 -n 25 --no-pager 2>/dev/null | tail -25; echo === wdt-unit; grep ExecStart /etc/systemd/system/wdt-feed.service; ls -la /etc/systemd/system/wdt-feed.service' 2>&1 | tail -70
