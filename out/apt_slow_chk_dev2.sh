#!/bin/sh
echo "=== resolv.conf ls ==="; ls -l /etc/resolv.conf; cat /etc/resolv.conf
echo "=== nmcli dns (wlan0) ==="; nmcli -f GENERAL.STATE,IP4.DNS,IP4.GATEWAY,IP4.ADDRESS dev show wlan0 2>/dev/null | head -8
echo "=== getent tuna ==="; timeout 8 getent hosts mirrors.tuna.tsinghua.edu.cn; echo "rc=$?"
echo "=== getent ports ==="; timeout 8 getent hosts ports.ubuntu.com; echo "rc=$?"
echo "=== wget https release ==="; timeout 12 wget -q -T 8 -O /dev/null --server-response https://mirrors.tuna.tsinghua.edu.cn/ubuntu/dists/noble/Release 2>&1 | head -4; echo "wget_rc=$?"
echo "=== ping gw ==="; ping -c 2 -W 2 192.168.0.1 2>&1 | tail -2
echo "=== ping 223.5.5.5 ==="; ping -c 2 -W 2 223.5.5.5 2>&1 | tail -2
echo "=== apt source file ==="; head -8 /etc/apt/sources.list.d/ubuntu.sources
echo APTCHK2_DONE
