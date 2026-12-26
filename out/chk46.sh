#!/bin/bash
H=192.168.0.46
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@$H"
ping -c 1 -W 2 $H >/dev/null 2>&1 && echo PING_OK || echo PING_FAIL
$SSH 'uname -a; uptime; df -h / | tail -1; echo ---rootfs-img; ls -la /home/gauguin/rootfs.img 2>/dev/null || echo none; echo ---nm; ls -la /etc/NetworkManager/system-connections/ /run/NetworkManager/system-connections/ 2>/dev/null; echo ---shadow; awk -F: "{print \$1, length(\$2)}" /etc/shadow | grep -E "^(root|gauguin) "; echo ---fs; tune2fs -l /dev/sda35 2>/dev/null | grep -E "Filesystem volume name|Filesystem UUID|Block count|Block size|Filesystem features"; echo ---mounts; mount | grep " /dev/sda" | head -6; echo ---mem; free -m | head -2' 2>&1 | tail -32
