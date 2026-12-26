#!/bin/bash
D=/home/yao14/gauguin/tmp/rootfs_unpack
L=/home/yao14/gauguin/tmp/rsync_root.log
s1=$(sudo du -sk $D | cut -f1)
f1=$(sudo find $D -type f | wc -l)
sleep 30
s2=$(sudo du -sk $D | cut -f1)
f2=$(sudo find $D -type f | wc -l)
echo "size_kb: $s1 -> $s2 (+$((s2-s1)) KB in 30s = $(( (s2-s1)/30 )) KB/s)"
echo "files: $f1 -> $f2"
tail -2 $L
timeout 8 ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.56 'echo DEVUPTIME=$(cut -d" " -f1 /proc/uptime); dmesg | tail -2; uptime' 2>&1 | tail -5
