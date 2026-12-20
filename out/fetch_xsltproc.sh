#!/bin/bash
set -u
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
echo "=== device libs ==="
$SSH "dpkg -l libxslt1.1 libxml2 2>/dev/null | tail -2"
V=$($SSH "dpkg-query -W -f='\${Version}' libxslt1.1 2>/dev/null")
echo "device libxslt1.1 version: $V"
U=http://ports.ubuntu.com/ubuntu-ports/pool/main/libx/libxslt/
curl -sS -m 30 "$U" -o /tmp/libxslt_index.html
grep -oE 'xsltproc_[^"]+_arm64\.deb' /tmp/libxslt_index.html | sort -u | tail -6
F="xsltproc_${V}_arm64.deb"
if ! grep -q "$F" /tmp/libxslt_index.html; then
  F=$(grep -oE 'xsltproc_1\.1\.39[^"]+_arm64\.deb' /tmp/libxslt_index.html | sort -u | tail -1)
fi
echo "picked: $F"
curl -sS -m 60 -o /tmp/$F "$U$F" && ls -l /tmp/$F
$SCP /tmp/$F root@192.168.0.56:/tmp/
$SSH "dpkg -i /tmp/$F 2>&1 | tail -4; command -v xsltproc; xsltproc --version 2>&1 | head -2"
