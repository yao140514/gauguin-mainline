#!/bin/bash
U=http://ports.ubuntu.com/ubuntu-ports/pool/main/d/dbus/
grep -oE 'libdbus-1-dev_1\.14\.10[^"]+_arm64\.deb' /tmp/dbus_index.html | sort -u
F=$(grep -oE 'libdbus-1-dev_1\.14\.10-4ubuntu4\.2_arm64\.deb' /tmp/dbus_index.html | head -1)
[ -z "$F" ] && F=$(grep -oE 'libdbus-1-dev_1\.14\.10[^"]+_arm64\.deb' /tmp/dbus_index.html | sort -u | tail -1)
echo "picked: $F"
curl -sS -m 60 -o /tmp/$F "$U$F" && ls -l /tmp/$F
scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null /tmp/$F root@192.168.0.56:/tmp/
ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56 "dpkg -i /tmp/$F 2>&1 | tail -5; pkg-config --modversion dbus-1 2>&1"
