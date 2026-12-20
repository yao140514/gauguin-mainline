#!/bin/sh
echo "=== apt sources ==="; cat /etc/apt/sources.list 2>/dev/null; ls /etc/apt/sources.list.d/ 2>/dev/null; cat /etc/apt/sources.list.d/* 2>/dev/null | head -20
echo "=== resolv.conf ==="; cat /etc/resolv.conf
echo "=== route ==="; ip route 2>/dev/null | head -5; ip -4 addr show | grep inet | head -5
echo "=== dns time ==="; time getent hosts ports.ubuntu.com 2>&1 | head -3
echo "=== curl headers (5s) ==="; which curl wget; timeout 6 curl -sI -m 5 http://ports.ubuntu.com/ubuntu-ports/dists/noble/Release 2>&1 | head -3
echo "=== apt proxy conf ==="; ls /etc/apt/apt.conf.d/ | head -20; grep -rn "Proxy\|proxy" /etc/apt/apt.conf.d/ /etc/apt/apt.conf 2>/dev/null | head -5
echo "=== nmcli ==="; nmcli -t general status 2>&1 | head -3
echo APTCHK_DONE
