#!/bin/bash
H=192.168.0.56
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@$H"
$SSH 'echo === ip; ip -4 -o addr show wlan0 2>/dev/null; echo === uptime; uptime; echo === shadow; grep -E "^(root|gauguin):" /etc/shadow | cut -c1-32; echo === wdt; grep ExecStart /etc/systemd/system/wdt-feed.service; systemctl is-active wdt-feed; echo === nplog; cat /tmp/np_apply.log 2>/dev/null; echo === sshd; grep -i "^PermitEmptyPasswords" /etc/ssh/sshd_config; echo === dmesg; dmesg | tail -3' 2>&1 | tail -22
